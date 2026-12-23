# Chromium checkout

If `src/` is missing, it was probably deleted to free disk space. Running
`/Users/Shared/code/dotfiles/chromium/restore_checkout.sh` brings it back, but
takes hours: read `building.md` beside that script first.

Notes for this checkout are linked into `src/`:

- **Before building**: read `src/building.md`.
- **Before investigating a Chrome bug the user reports** (a regression, a broken
  shortcut, behavior their Chrome shows but others' don't): read
  `src/reproducing.md` first. It lists the checks to run before bisecting or
  reproducing, and past bugs that may already explain the new one.
- **Pending work** lives in `src/tasks.md`.

The notes are symlinks into the dotfiles repo, at
`/Users/Shared/code/dotfiles/chromium/`; edit them there.
