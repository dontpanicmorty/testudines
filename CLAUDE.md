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

## Rules for changes
- Keep each commit about this app only.
- Never put personal information in this app: no names, usernames, email addresses, home-folder paths, machine names or personal file and folder names. That covers code, scripts, docs, tests, sample data, comments and build settings such as bundle identifiers. Building or running the app must never require personal information.
- No Claude Code watermarks or attribution: no `Co-Authored-By: Claude` trailers or "Generated with Claude Code" lines in commits, pull requests, releases or files.
- Keep plans for deferred or prospective work out of this folder.
