# buenaobra.net: Lester's resume site and job profiles

Static resume site (`site/`, Cloudflare Pages project `buenaobra`) plus the text of every job-site profile.
The CV is the source of truth: `site/resume.html`. Lester is "Lester"; public email marklester@buenaobra.net.

## Layout
- `site/`: deployed output (plain HTML/CSS/JS, no build step). `site/_headers` holds the security headers.
- `PROFILE.md`, `LINKEDIN.md`, `JOB-PROFILES.md`, `job-search/`: private, git-ignored, never committed. `PROFILE.md` is the fact base (§3 telco dates, §5 Toolbox); `JOB-PROFILES.md` is the paste text and per-site edit quirks.
- `tools/`: `deploy.ps1`, `release-cv.ps1`, `serve.ps1`, `build-resume.ps1`, `build-icons.ps1`, `build-diagram.py`. `README.md` says what each does.
- `.claude/skills/cv-sync/`: the `/cv-sync` skill.
- `.scratch/` (git-ignored): handoffs and plans.

## Build, preview, deploy
- Preview: `pwsh tools/serve.ps1`, then http://localhost:8787.
- Resume PDF: `pwsh tools/release-cv.ps1` (builds `site/resume.pdf`, enforces at most 2 pages, writes `job-search/cv-release/changes.md`).
- Deploy: `pwsh tools/deploy.ps1` (Wrangler to Pages, branch `main`; needs the `CLOUDFLARE_API_TOKEN` user variable). Deploying is public: ask Lester first.
- Pages keeps old deployments for one-click rollback.

## Never publish (site, CV, any profile)
- RKON's clients, salary, home address.
- Angkas and Lalamove riding today (he still rides some weekends); the M365 Ambassador resignation reason.
- Not hands-on, so off every list: Huntress, Hudu, Sophos, KnowBe4.
- Never "Bachelor of Arts" on the site or CV: UE Caloocan Communication Arts 2007–2009, not completed. Upwork keeps "Bachelor of Arts (BA)" and OnlineJobs.ph keeps "Bachelor's degree" on purpose; leave them.
- Lesson count is "more than 20,000", never 26,000.
- The Kalutasan contract bars serving US virtual-tech-support competitors (engagement + 12 months), plus confidentiality and non-disparagement. The site must not pitch freelance IT support to US businesses, and must not spell out the Genie Health / M365 Ambassador overlap. LinkedIn shows real Effective Consulting dates (Feb 2025–Jan 2026); site and CV show years only.
- Passing remarks Lester makes are context. Ask "want this on the site?" before adding anything he only mentioned.

## CV change propagation
Any edit to `site/resume.html` updates, in the same piece of work: the resume PDF, Upwork, Indeed, SEEK/Jobstreet/Jobsdb (one shared profile), LinkedIn, OnlineJobs.ph, Contra, the GitHub profile README, and `JOB-PROFILES.md`. Run `/cv-sync`; do not wait to be asked. Ask before committing or deploying. Keep LinkedIn "Notify network" off. Never post or announce.

## Job-profile naming
- Embedded in the client's team: client first, e.g. "Wellington Management (contracted through Cognizant)", "Genie Health (contracted through Remoworks)", "Microsoft (contracted through Upwork / GigPlus)".
- BPO account work: BPO first, e.g. "AFNI Philippines (Verizon account)", "VXI (AT&T U-verse account)".
- LinkedIn: the Organization field links the employer's company page, so the client goes in the description's first line ("Client: Wellington Management.").
- Titles are the CV titles. Telecom bullets: 100% CSAT plus case notes; the SME promotion belongs to Teleperformance.
- Upwork has Lalamove + Angkas as one "Other experiences" entry; other sites list two dated roles.
- Settled, don't reopen: Upwork says "Tagalog" (no Filipino option); Indeed has only Manila; Indeed summary ends "Portfolio: buenaobra.net"; SEEK keeps three separate telecom entries and shows the incomplete degree as "In progress" with a clarifying line.

## Browser
Signed-in sites: the Claude extension in Microsoft Edge (`list_connected_browsers`, pick Edge). The built-in pane fails Cloudflare Turnstile on Upwork and cannot upload files; LinkedIn, Indeed, SEEK and OnlineJobs.ph worked in it. SEEK drawers are React: Escape closes without saving; click the drawer heading to dismiss autocomplete; re-locate elements after a save. OnlineJobs.ph text is edited in place. Per-site details: `JOB-PROFILES.md` "How to edit each site".

## Git
Repo `forgejo:marklesterb28/buenaobra.net.git`. Set the git identity per repo (public noreply email). Ask before commit; never push without a yes.

## Agent skills

### Issue tracker
Forgejo issues on the repo above. See `docs/agents/issue-tracker.md`.

### Domain docs
Single-context: `GLOSSARY.md` and `docs/adr/` at the root, created when terms or decisions settle. See `docs/agents/domain.md`.
