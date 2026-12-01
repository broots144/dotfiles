#!/bin/bash
# bin/w144-setup with stubbed gh, just and swiftc: no network, no real settings.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
export GIT_CONFIG_GLOBAL="$t/gitconfig" GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid \
  GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
url=https://github.com/workshop144/w144-saver.git
git init -q -b main "$t/up"; echo a > "$t/up/f"; git -C "$t/up" add f; git -C "$t/up" commit -qm init
# The GitHub URL resolves to the local repo; remote.origin.url still reads as GitHub.
git config --file "$t/gitconfig" "url.$t/up.insteadOf" "$url"
mkdir "$t/bin"
cat > "$t/bin/gh" <<S
#!/bin/bash
echo "gh \$*" >> "$t/log"
case "\$1 \$2" in
  "auth status") [ ! -e "$t/signed-out" ] ;;
  "repo clone") git clone -q $url "\$4" ;;
esac
S
printf '#!/bin/bash\necho "just $* in $(pwd -P)" >> "%s/log"\nexit "${JUST_RC:-0}"\n' "$t" > "$t/bin/just"
printf '#!/bin/bash\n' > "$t/bin/swiftc"
chmod +x "$t/bin/"*
d="$t/home/dev/workshop144/w144-saver"
fail=0
run() { : > "$t/log"; rc=0; HOME="$t/home" PATH="$t/bin:$PATH" "$here/bin/w144-setup" >"$t/out" 2>&1 || rc=$?; }
ran() { grep -q '^just setup in .*/w144-saver$' "$t/log"; }
good() { run; if [ "$rc" != 0 ] || ! ran; then echo "FAIL: $1"; cat "$t/out"; fail=1; fi; }
bad() { run; if [ "$rc" = 0 ] || ran || ! grep -q "$2" "$t/out"; then echo "FAIL: $1"; cat "$t/out"; fail=1; fi; }

touch "$t/signed-out";                              bad "signed out" "gh auth login"
[ ! -e "$d" ] || { echo "FAIL: cloned while signed out"; fail=1; }
rm "$t/signed-out";                                 good "first run clones and runs setup"
grep -q 'repo clone' "$t/log" || { echo "FAIL: no clone"; fail=1; }
good "second run"
grep -q 'repo clone' "$t/log" && { echo "FAIL: cloned twice"; fail=1; }
echo b > "$t/up/f"; git -C "$t/up" commit -qam two; good "fast-forwards"
[ "$(cat "$d/f")" = b ] || { echo "FAIL: not updated"; fail=1; }
echo x > "$d/f";                                    bad "dirty clone" "uncommitted"
git -C "$d" checkout -q f
echo x > "$d/new";                                  bad "untracked file" "uncommitted"
rm "$d/new"
git -C "$d" switch -qc other;                       bad "other branch" "not on main"
git -C "$d" switch -q main
git -C "$d" remote set-url origin https://github.com/someone/w144-saver.git
bad "other origin" "not a clone"
git -C "$d" remote set-url origin "$url"
JUST_RC=3 run; [ "$rc" = 3 ] || { echo "FAIL: setup's exit code is lost"; fail=1; }
rm "$t/bin/swiftc"; mkdir "$t/nobin"; ln -s "$(command -v git)" "$t/nobin/git"
rc=0; HOME="$t/home" PATH="$t/bin:$t/nobin:/bin" "$here/bin/w144-setup" >"$t/out" 2>&1 || rc=$?
{ [ "$rc" = 1 ] && grep -q 'swiftc is missing' "$t/out"; } || { echo "FAIL: missing tool"; cat "$t/out"; fail=1; }
# dot and the installers must never call it.
if grep -rn w144-setup "$here/bin/dot" "$here/macos" "$here"/*/install.sh "$here/script/install" "$here/script/bootstrap"; then
  echo "FAIL: something unattended calls w144-setup"; fail=1
fi
(( fail == 0 )) && echo "ok w144-setup"
exit "$fail"
