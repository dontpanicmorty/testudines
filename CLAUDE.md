# Git safety rules for this repository

These rules are absolute and override any general assumption that finishing
a task includes committing/pushing it.

1. **Never stage, commit, or push any change on the `main` branch.** If work
   needs to happen, do it on a separate branch, or ask the developer how
   they want to branch it before touching git at all.
2. **Never stage, commit, or push any change without the developer's
   express, explicit confirmation for that specific action, given in that
   specific conversation.** A prior approval for one commit/push does not
   carry over to the next one — ask again every time. Completing the
   underlying file edits is not the same as being authorized to commit
   them; those are two separate steps requiring two separate green lights.

If in doubt, leave the changes staged/unstaged in the working tree and ask
before running `git commit` or `git push`.

## Where this app is developed
This app is developed inside a larger private repository, under `apps_and_builds/testudines/`. An automated sync publishes the folder, and only that folder, to its own public repository. Make changes in the private repository, not in a clone of the public one: the next sync replaces the public history.
- Keep commits that touch this folder about this app only. Their messages are copied to the public repository.
- Never put personal information in this app: no names, usernames, email addresses, home-folder paths, machine names or personal file and folder names. That covers code, scripts, docs, tests, sample data, comments and build settings such as bundle identifiers. Building or running the app must never require personal information.
- No Claude Code watermarks or attribution: no `Co-Authored-By: Claude` trailers or "Generated with Claude Code" lines in commits, pull requests, releases or files.
- Save deferred or prospective work as a plan in the private repository's `planned_work/testudines/`, not in this folder.
- This app's own `.github/workflows` don't run: GitHub Actions are switched off in the public repository, and inside the private repository only the root `.github/` is read.
