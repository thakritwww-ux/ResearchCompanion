# Stage 1f findings: capture on real sites (Safari and Chrome)

Recorded by the user on 16 Dec 2026 with `swift run realsites record <name>`; judged by the tool against the copied text (B). Raw captures stay in `out/` (git-ignored, personal content). Opera: not installed, not tested.

## 1. Site × method table

PASS = at least 95% of the copied text found; PARTIAL = 50–95%; FAIL = under 50% or nothing. Times exist only for recordings made after the timing fix (commit 4cac82e); earlier rows read 0 ms because of the bug.

| Site | Browser | A Accessibility | B Copy | C Screen text | Notes |
|---|---|---|---|---|---|
| R1 Google search | Chrome | PASS 98% | PASS | PARTIAL 95% | |
| R1 Google search | Safari | PASS 99%, 118 ms | PASS, 165 ms | PARTIAL 51%, 1,859 ms | Redone after review round 1 (an AI overview answer, Thai) |
| R2 Docs, screen reader off | Safari | FAIL 0% | PASS | PARTIAL 91% | |
| R2 Docs, screen reader off | Chrome | FAIL 0%, 68 ms | PASS, 355 ms | PARTIAL 87%, 1,163 ms | |
| R3 Docs, screen reader on | Safari | FAIL 0% | PASS | PASS 98% | A sees the menus (the Accessibility menu appears) but not the document |
| R3 Docs, screen reader on | Chrome | FAIL 0%, 73 ms | PASS, 136 ms | PARTIAL 87%, 1,221 ms | Redone after review round 1 with the user told to confirm the tick in Tools → Accessibility (not seen by Claude) |
| R4 Gmail, one email | Safari | read 158 chars, 653 ms | FAIL, 192 ms | 100% of A's text, 1,859 ms | Gmail's copy gave no plain text, so the tool could not judge; C contained all of A's selection (checked by hand) |
| R5 Article (Wikipedia) | Safari | PASS 96%, 87 ms | PASS, 288 ms | PARTIAL 94%, 1,957 ms | |
| R5 Article (Wikipedia) | Chrome | PARTIAL 88% | PASS | PARTIAL 88% | |
| R6 PDF | Safari | FAIL (no web page) | PASS (backup route) | PARTIAL 83% | Safari's PDF view is not a web area; ⌘C needed the system-wide route |
| R7 YouTube | Safari | PASS 99%, 187 ms | PASS, 228 ms | PASS 98%, 3,629 ms | Third recording (16 Dec, after review round 1): title, channel, views and full description selected; earlier runs had selected other parts of the page |
| R8 User's pick (vlr.gg) | Safari | PARTIAL 91% | PASS | PARTIAL 65% | |

Clipboard restored: yes in all 12 saved recordings, every type compared byte for byte.

Chrome's accessibility switch was refused every time (`AXManualAccessibility` error -25205 "attribute unsupported", `AXEnhancedUserInterface` -25208 "not implemented"), yet A still read Google (98%) and Wikipedia (88%) in Chrome. So the switch is not what makes Chrome readable here; Chrome builds its tree when an accessibility client asks.

Answers to the prompt's questions:
- R1: results were read nearly whole by A in both browsers (Chrome 98%, Safari 99%).
- R2/R3: **Accessibility (A) did not read the Google Docs text in Safari or Chrome, with screen-reader support off or on** (Chrome "on" as reported by the user). Copy reads Docs in full; screen text reads 87–98%. Stop point S3 is not triggered (a method does read Docs).
- R4: body only, yes: A read just the selected part of the open email, without the inbox.
- R5: headings and paragraphs kept (A 96% in Safari).
- R6: the PDF text is real text (copy got all 25 lines), not only an image; A cannot reach it.
- R7: yes: title, channel, view count and description were read by all three methods (A 99%, C 98%); comments and suggestions were not selected, so they did not appear.

## 2. Recommended capture order

1. **A, Accessibility** first: fastest (68–653 ms), silent, nothing on the clipboard, and it knows headings and links. Fails on Google Docs and PDFs, partial on some pages.
2. **B, Copy** when A returns nothing: read every site except Gmail as plain text, about 200–350 ms. Cost: it presses ⌘C in the user's browser and briefly uses the clipboard (restored every time here, but a clipboard manager would still see it). Gmail needs the rich-text or HTML version read as well (not built).
3. **C, Screen text** last: works where both fail, but needs Screen Recording permission, is the slowest (1.2–2 s), only sees what is on screen, misreads some words, and picks up the browser's own tab bar and address bar (cropping to the page area is not built).

## 3. Raw vs cleaned

Fixed after review round 1: the cleaner drops a button label only if that text is never content on the page, and drops only bullet marks, not other symbol lines (self-test 6); the copy method now refuses to press ⌘C if any part of the clipboard cannot be saved (self-test 7). After the YouTube redo, the image placeholder character (U+FFFC, left by icons) is also dropped.


Google Docs list, copied (B), before the list fix the cleaner merged three items into one line:

| Raw (B-copy.txt) | Cleaned, first version | Cleaned, after fix 4cac82e |
|---|---|---|
| `( whatever )smoked paprika` / `salt` / `pepper` (one item per line) | `( whatever )smoked paprika salt pepper` | one item per line, as raw |

vlr.gg stats page (A): the first cleaner added the site to every same-site link (`30d — vlr.gg`, `60d — vlr.gg`). Fixed after the recordings: the site name is added only for links to another site (self-test 5). Existing `cleaned.txt` files were made before this fix.

User's judgement (R5 article): "cleaned is easier to read, nothing missing".

Panel recommendation (proposal, decision still the user's): show the cleaned passage capped at about 8 lines with "Show more" and the original text one tap away, as in the prompt's design note; the panel frame stays fixed and only the content scrolls (also fixes the top border, Live.swift:19).

## 4. What was verified, and by whom

- Verified by the tool: the table above, clipboard restoration, the seven self-tests (`swift run realsites selftest`, all PASS), Chrome's switch error codes.
- Verified by Claude by hand: Gmail's screen text contains 100% of A's selection; which page each recording was taken on (from its saved address).
- Verified only by the user: readability of the cleaned R5 article; that each page was the one intended.
- Not verified: the Chrome Docs screen-reader tick (user-reported); Opera; speed on most rows (recorded before the timing fix); whether the switch errors matter on other Chrome pages.
- Not built (limits): cleaned versions of the whole page (A-page) and of screen text (C); only the selection is cleaned.
- Skipped: cropping screen text to the page area; reading Gmail's rich-text clipboard; recleaning old recordings.

## 5. Lesson

Score every method against one independent reference and record which page it actually came from, otherwise a wrong page or an empty reference looks like a result.
