#!/usr/bin/env bash
#
# Test: bootstrap these dotfiles in a clean Debian container and assert a
# usable shell comes out. Requires docker.
#
#   ./scripts/test-debian.sh                 # trixie
#   IMAGE=debian:bookworm-slim ./scripts/test-debian.sh

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${IMAGE:-debian:trixie-slim}"

docker run --rm -i -v "$DOTFILES":/src:ro "$IMAGE" bash -s <<'EOF'
set -u
fail=0
check() {  # check <name> <expected-empty-or-value> ...
  if [ "$2" = "$3" ]; then echo "  ok    $1"
  else echo "  FAIL  $1"; echo "        expected: [$3]"; echo "        actual:   [$2]"; fail=1; fi
}

apt-get update -qq >/dev/null 2>&1
apt-get install -y -qq util-linux >/dev/null 2>&1   # `script`, for a pty
cp -a /src /work && chown -R root:root /work

/work/scripts/bootstrap-debian.sh >/tmp/bootstrap.log 2>&1
rc=$?
if [ $rc -ne 0 ]; then echo "  FAIL  bootstrap exited $rc"; tail -20 /tmp/bootstrap.log; exit 1; fi
echo "  ok    bootstrap exits 0"
nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1   # plugin install
zsh -ic true >/dev/null 2>&1                        # antidote clone

# dotbot linked the shell configs (fails if ~/.bashrc collides)
check "zshrc is a symlink"  "$([ -L ~/.zshrc ] && echo yes)"  "yes"
check "bashrc is a symlink" "$([ -L ~/.bashrc ] && echo yes)" "yes"

# shells start without errors (pty, so zle is available). script(1) forwards
# EOF from /dev/null and the pty sometimes echoes it as a lone ^D: ignore that.
check "zsh starts silently" \
  "$(script -qec 'zsh -ic true' /dev/null </dev/null 2>&1 | tr -d '\r' | grep -v '^$' | grep -vxF '^D' || true)" ""
check "bash starts silently" \
  "$(bash -lic true 2>&1 | grep -v 'job control\|process group' || true)" ""

# no host-specific or unexpanded-tilde entries leak onto PATH
check "PATH is clean" \
  "$(zsh -ic 'echo $PATH' 2>/dev/null | tr ':' '\n' | grep -c '^~\|/Users/')" "0"

# nvim starts clean and telescope actually installed (it silently never did)
check "nvim starts silently" "$(nvim --headless +qa 2>&1)" ""
check "telescope installed" \
  "$([ -d ~/.local/share/nvim/lazy/telescope.nvim ] && echo yes)" "yes"

# macOS-only configs are not left lying around
check "no macOS configs in HOME" \
  "$(ls -a ~ | grep -cE '^\.(skhdrc|yabairc|Brewfile)$')" "0"

exit $fail
EOF
