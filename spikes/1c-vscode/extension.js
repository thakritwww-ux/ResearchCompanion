// Spike 1c: can a VS Code extension report (1) the editor selection, (2) the file's diagnostics,
// (3) the text selected in the integrated terminal? Throwaway code. Key: ctrl+alt+r.
// Terminal text uses the stable command "copy terminal selection" + the clipboard, not the proposed
// Terminal.selection API (that needs VS Code Insiders). shortcut: overwrites the clipboard for a moment
// (text only is restored); upgrade = the proposed API or reading terminal output another way.
const vscode = require('vscode');
const fs = require('fs');
const os = require('os');
const path = require('path');

const channel = vscode.window.createOutputChannel('RC spike 1c');
const delay = (ms) => new Promise((r) => setTimeout(r, ms));

async function report() {
  const out = [];
  const ed = vscode.window.activeTextEditor;
  if (ed) {
    const s = ed.selection;
    out.push(`EDITOR SELECTION (${vscode.workspace.asRelativePath(ed.document.uri)}, lines ${s.start.line + 1}-${s.end.line + 1}):\n${ed.document.getText(s) || '(empty)'}`);
    const d = vscode.languages.getDiagnostics(ed.document.uri);
    out.push(`DIAGNOSTICS (${d.length}):\n` + d.map((x) => `line ${x.range.start.line + 1}: ${vscode.DiagnosticSeverity[x.severity]}: ${x.message}`).join('\n'));
  } else {
    out.push('No active text editor.');
  }
  const saved = await vscode.env.clipboard.readText();
  let term;
  try {
    await vscode.env.clipboard.writeText('');  // empty sentinel: still empty after the command = nothing selected
    await vscode.commands.executeCommand('workbench.action.terminal.copySelection');
    term = await vscode.env.clipboard.readText();
  } catch (e) {
    term = `(terminal read failed: ${e})`;
  } finally {
    await vscode.env.clipboard.writeText(saved);  // always put the user's clipboard text back
  }
  out.push(`TERMINAL SELECTION:\n${term || '(none)'}`);
  const text = out.join('\n\n');
  channel.clear();
  channel.appendLine(text);
  channel.show(true);  // true = do not take focus
  return text;
}

// Automatic check (no key press): RC_SELFTEST=1 RC_REPORT_FILE=<path> when launching VS Code.
async function selftest() {
  const file = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'rc1c-')), 'selftest.json');
  fs.writeFileSync(file, '{\n  "a": 1,\n  "b": \n}\n');  // invalid JSON: the built-in JSON support reports it
  const ed = await vscode.window.showTextDocument(await vscode.workspace.openTextDocument(file));
  ed.selection = new vscode.Selection(1, 2, 1, 8);
  for (let i = 0; i < 30 && !vscode.languages.getDiagnostics(ed.document.uri).length; i++) await delay(500);
  const t = vscode.window.createTerminal();
  t.show();
  await delay(6000);
  t.sendText('echo "ZeroDivisionError: selftest"');
  await delay(3000);
  await vscode.commands.executeCommand('workbench.action.terminal.selectAll');
  const text = await report();
  fs.writeFileSync(process.env.RC_REPORT_FILE, text);
}

exports.activate = (ctx) => {
  ctx.subscriptions.push(vscode.commands.registerCommand('rc.report', report));
  if (process.env.RC_SELFTEST) selftest().catch((e) => fs.writeFileSync(process.env.RC_REPORT_FILE, 'SELFTEST ERROR: ' + e));
};
