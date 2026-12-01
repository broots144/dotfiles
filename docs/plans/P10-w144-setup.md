# P10: wallpaper and screensaver on a new Mac

Asked 2026-12-01: a new Mac should get the same wallpaper and screensaver as n0 and book.

- `bin/w144-setup`, run by hand once after `gh auth login`: clones workshop144/w144-saver
  (private) when missing, fast-forwards it, runs its `just setup`.
- The artwork and the code that changes settings stay in that repo. This repo is public and
  carries only the command.
- Not in `set-defaults.sh` or an `install.sh`: `dot` runs those, and would undo a wallpaper
  picked by hand, or stop on a Mac that is not signed in to GitHub yet.
- It runs code from the clone, so it refuses one whose origin is another repo, that is not on
  main, or that has uncommitted changes.

Gate: `just verify-phase-10`.
