---
name: cv-sync
description: Propagate a change in Lester's CV (site/resume.html) to the resume PDF, buenaobra.net and every job profile (Upwork, LinkedIn, Indeed, SEEK/Jobstreet/Jobsdb, OnlineJobs.ph, Contra, GitHub README) and JOB-PROFILES.md. Use after any resume.html edit, or when asked to sync, update or check the job profiles.
---

# cv-sync

Goal: every site reads the same as the CV, with the fewest browser round trips. The per-site quirks
live in `JOB-PROFILES.md` → "How to edit each site". Read only the section for the site you are on,
and add any new quirk you hit there (that file is the single source; don't copy quirks into this skill).

## 1. Local release (one command)

```powershell
pwsh tools/release-cv.ps1            # compares with HEAD (dirty) or the commit before the last CV change
pwsh tools/release-cv.ps1 -Since <ref>
```

It builds `site/resume.pdf`, checks the page count (limit 2), renders `page-N.png` previews, copies
`Mark-Lester-Buenaobra-Resume.pdf`, and writes `job-search/cv-release/changes.md`. Open the PNGs with the
Read tool instead of taking browser screenshots. `changes.md` lists the changed lines and a checklist
of sites and JOB-PROFILES.md sections to update; work only through that list.
Exit code 1 means a problem (too many pages, previews unavailable): fix or report it first.

Deploy is `pwsh tools/deploy.ps1` (or `release-cv.ps1 -Deploy`). Ask Lester first, every time.

## 2. Update JOB-PROFILES.md first

Rewrite the affected paste text from the CV wording, following the naming rule at the top of the
file. Then the site edits are copy-paste from that file.

## 3. Each site (Claude in Chrome, in Edge)

Load the browser tools in one ToolSearch call (include `javascript_tool`, `find`, `file_upload`).
On each site's edit form, paste `helpers.js` (next to this file) into ONE `javascript_tool` call.
Then:

| Call | Use |
|---|---|
| `cvs.fields()` | list visible text fields and their labels |
| `cvs.lint(text, {max: 5000, noLinks: true})` | before pasting: length limit, links, stray spaces |
| `cvs.set('About', text)` | native setter + input/change events, then read-back |
| `cvs.check('About', text)` | confirms the value; shows the first difference if not |
| `cvs.notifyNetwork()` | LinkedIn: every "Notify network" switch must be `on: false` |

Targets are a CSS selector or visible label/aria-label/placeholder text. Pass long text as a JSON
string literal. After `cvs.set`, do one real keystroke in the field (click it, then `End`, `space`,
`Backspace` with the computer tool) so the site's Save registers, run `cvs.check` again, then click
Save yourself. Re-paste `helpers.js` after any navigation.

Limits to lint against: Upwork title 70, Upwork overview 5000 with `noLinks: true`,
Upwork "Other experiences" subject 70, Contra bio 400.

Resume file uploads (`file_upload` with `job-search/cv-release/Mark-Lester-Buenaobra-Resume.pdf`):
SEEK (make it default, delete the old copy; deleting needs Lester's OK) and OnlineJobs.ph
(UPDATE RESUME).

## Rules (Lester's)

- Never post, share or announce. LinkedIn "Notify network" stays off.
- Lester types his own passwords; if a site wants a sign-in, ask him to sign in and wait.
- Ask before committing, deploying, pushing (GitHub README) or deleting.
- Don't reopen settled choices listed in the job-profile-conventions memory (Upwork BA, Tagalog, Manila on Indeed, ...).

## Finish

Tick the boxes in `changes.md`, spot-check one SEEK sister site, and report which sites changed and
anything left for Lester (uploads he must do, approvals).

## Testing the helpers

`test/index.html` mimics a controlled (React-style) form. Serve it with
`pwsh tools/serve.ps1 -Port 8799 -Root .claude/skills/cv-sync/test`, then run `cvs.set` / `cvs.check`
and compare with `window.state`. Copy `helpers.js` into `test/` after editing it.
