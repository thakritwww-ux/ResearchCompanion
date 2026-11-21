"""Guardrail tests using temporary repositories and a simulated Codex response."""

import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import milestone_review as runner


class ReviewTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.root = Path(self.directory.name).resolve()
        real_run = subprocess.run
        def guard(command, **kwargs):
            if command[0] == "codex":
                raise AssertionError("Unit tests must never launch real Codex.")
            return real_run(command, **kwargs)
        guard_patch = patch.object(runner.subprocess, "run", side_effect=guard)
        guard_patch.start()
        self.addCleanup(guard_patch.stop)
        self.git("init", "-b", "stage-1")
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.invalid")
        (self.root / "prompts").mkdir()
        self.prompt = "prompts/stage-1.md"
        (self.root / self.prompt).write_text("Authorized test milestone")
        (self.root / "AI-NOTES.md").write_text("# Notes\n")
        self.commit()

    def git(self, *args):
        return subprocess.check_output(["git", "-C", str(self.root), *args], text=True).strip()

    def commit(self):
        self.git("add", ".")
        self.git("commit", "-qm", "Test checkpoint")

    def response(self, verdict="changes_needed", mutate=False, invalid=False):
        real_run = subprocess.run

        def run(command, **kwargs):
            if command[0] != "codex":
                return real_run(command, **kwargs)
            self.assertEqual(command[command.index("--sandbox") + 1], "read-only")
            self.assertNotIn("CODEX_API_KEY", kwargs["env"])
            self.assertNotIn("OPENAI_API_KEY", kwargs["env"])
            output = Path(command[command.index("--output-last-message") + 1])
            output.write_text(json.dumps({"verdict": verdict, "summary": "Test result",
                "findings": [{}] if invalid else [{"category": "untested", "file": self.prompt,
                              "line": 1, "detail": "Simulated evidence."}]}))
            if mutate:
                (self.root / "unexpected.txt").write_text("Concurrent edit")
            return subprocess.CompletedProcess(command, 0)
        return patch.object(runner.subprocess, "run", side_effect=run)

    def test_two_rounds_baseline_and_notes_only(self):
        base = self.git("rev-parse", "HEAD")
        with self.response():
            self.assertEqual(runner.review(self.root, self.prompt), 2)
        self.assertEqual(self.git("diff", "--name-only"), "AI-NOTES.md")
        self.commit()
        with self.response("ready"):
            self.assertEqual(runner.review(self.root, self.prompt), 0)
        records = [json.loads(m.group(1)) for m in runner.MARKER.finditer(
            (self.root / "AI-NOTES.md").read_text())]
        self.assertEqual([r["round"] for r in records], [1, 2])
        self.assertTrue(all(r["base"] == base for r in records))
        self.commit()
        with self.assertRaisesRegex(ValueError, "Two review rounds"):
            runner.review(self.root, self.prompt)

    def test_dirty_main_and_duplicate_rejected(self):
        (self.root / "dirty.txt").write_text("Uncommitted")
        with self.assertRaisesRegex(ValueError, "Commit the milestone"):
            runner.review(self.root, self.prompt)
        self.commit()
        self.git("branch", "-m", "main")
        with self.assertRaisesRegex(ValueError, "stage branch"):
            runner.review(self.root, self.prompt)
        self.git("branch", "-m", "stage-1")
        head = self.git("rev-parse", "HEAD")
        record = dict(milestone=self.prompt, head=head, base=head, round=1, verdict="changes_needed")
        # Make a clean working tree with historical review metadata for its current HEAD.
        original_read = Path.read_text
        def read(path, *args, **kwargs):
            if path == self.root / "AI-NOTES.md":
                return "<!-- codex-review " + json.dumps(record) + " -->"
            return original_read(path, *args, **kwargs)
        with patch.object(Path, "read_text", read):
            with self.assertRaisesRegex(ValueError, "already reviewed"):
                runner.review(self.root, self.prompt)

    def test_concurrent_edit_and_invalid_response_not_recorded(self):
        with self.response(mutate=True):
            with self.assertRaisesRegex(ValueError, "Repository changed"):
                runner.review(self.root, self.prompt)
        self.assertEqual((self.root / "AI-NOTES.md").read_text(), "# Notes\n")
        self.commit()
        with self.response(invalid=True):
            with self.assertRaisesRegex(ValueError, "Invalid finding"):
                runner.review(self.root, self.prompt)

    def test_needs_user_stops_loop(self):
        with self.response("needs_user"):
            self.assertEqual(runner.review(self.root, self.prompt), 3)
        self.commit()
        with self.assertRaisesRegex(ValueError, "needs the user"):
            runner.review(self.root, self.prompt)

    def test_auth_failure_not_recorded(self):
        real_run = subprocess.run
        def fail(command, **kwargs):
            if command[0] == "codex":
                raise subprocess.CalledProcessError(1, command)
            return real_run(command, **kwargs)
        with patch.object(runner.subprocess, "run", side_effect=fail):
            with self.assertRaises(subprocess.CalledProcessError):
                runner.review(self.root, self.prompt)
        self.assertEqual((self.root / "AI-NOTES.md").read_text(), "# Notes\n")


if __name__ == "__main__":
    unittest.main()
