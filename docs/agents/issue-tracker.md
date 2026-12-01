# Issue tracker: Forgejo

Issues for this repo live in Forgejo: `forgejo:marklesterb28/buenaobra.net.git` (SSH host `forgejo`, 192.168.1.102:2222; web UI on the same server).

## Conventions

- No Forgejo CLI (`tea`, `fj`) is installed. Read and write issues in the Forgejo web UI through the Edge browser, or through the Forgejo REST API with a token Lester creates; never ask for the token in chat.
- Until a CLI exists, a skill that says "publish to the issue tracker" drafts the ticket as `.scratch/<feature-slug>/issues/<NN>-<slug>.md` (numbered from `01`, one file per ticket) and Lester or Claude pastes it into a Forgejo issue. The `.scratch/` file is the working copy; the Forgejo issue is the record.
- Ticket granularity: one ticket fits one fresh task session (see `~/.claude/WORKFLOW.md`).
- Decisions go in `docs/adr/`, not in issue comments.

## When a skill says "fetch the relevant ticket"

Open the Forgejo issue by number, or read the matching `.scratch/` file if a path was given.
