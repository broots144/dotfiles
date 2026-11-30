#!/bin/bash
# zsh/zshenv.symlink: Homebrew comes before the system directories in SSH commands, and only there.
set -euo pipefail
cd "$(dirname "$0")/.."
B=/opt/homebrew/bin
[ -x $B/brew ] || { echo "zshenv-path: no Homebrew in /opt/homebrew, skipped"; exit 0; }
run() { env -i HOME=/nonexistent SSH_AUTH_SOCK=x PATH="$1" ${2:+SSH_CONNECTION="$2"} /bin/zsh -fc 'source zsh/zshenv.symlink; print -r -- $PATH'; }
is() { [ "$2" = "$3" ] || { echo "FAIL $1: got $2, want $3"; exit 1; }; }
S=/usr/bin:/bin:/usr/sbin:/sbin
is "SSH command" "$(run $S c)" "$B:/opt/homebrew/sbin:$S"
is "Homebrew last is moved to the front" "$(run "$S:$B:/opt/homebrew/sbin" c)" "$B:/opt/homebrew/sbin:$S"
is "a nested shell keeps its order" "$(run "/venv/bin:$B:/opt/homebrew/sbin:$S" c)" "/venv/bin:$B:/opt/homebrew/sbin:$S"
is "not over SSH" "$(run $S)" "$S"
echo "zshenv-path ok"
