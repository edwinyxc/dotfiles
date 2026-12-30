#!/usr/bin/env bash
# Expand project variables inside nix-shell, never in the calling shell.
# shellcheck disable=SC2016
# Pass a built mkenv binary or use the one on PATH.
set -eo pipefail
gen=$(realpath "$(command -v "${1:-mkenv}")")
tmp=$(mktemp -d -t mkenv-test.XXXXXXXX)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/home" XDG_CONFIG_HOME="$tmp/home/.config" XDG_CACHE_HOME="$tmp/home/.cache"
mkdir "$HOME"
cd "$tmp"

# Reject conflicts before writing anything, even when the last file is a symlink.
mkdir conflict
ln -s missing conflict/requirements.txt
if "$gen" conflict 2>/dev/null; then exit 1; fi
test ! -e conflict/shell.nix && test -L conflict/requirements.txt || exit 1
"$gen" 'new folder'
cd 'new folder'
for f in .envrc .gitignore requirements.txt shell.nix; do test -f "$f"; done
echo '# local changes' >>shell.nix
if "$gen" 2>/dev/null; then exit 1; fi
grep -Fxq '# local changes' shell.nix
nix-shell --run 'set -e
  test "$ENV_ROOT" = "$PWD"
  test -x "$NIX_LD"
  fhs test -x /lib64/ld-linux-x86-64.so.2
  nix-ld "$(command -v bash)" -c "exit 0"'
test ! -e .mamba && test ! -e .venv || exit 1

sed -i 's/# mamba =/mamba =/' shell.nix
nix-shell --run 'set -e
  test "$CONDA_PKGS_DIRS" = "$PWD/.mamba/pkgs"
  fhs micromamba create --no-rc --offline -y -n dev
  test -e .mamba/envs/dev/conda-meta/history
  mkdir -p .mamba/envs/dev/bin
  ln -s "$(command -v bash)" .mamba/envs/dev/bin/python
  fhs test "$PWD/.mamba/envs/dev" = "$(fhs printenv CONDA_PREFIX)"'
test ! -d "$HOME/.mamba/envs/dev"

sed -i 's/# venv =/venv =/' shell.nix
if nix-instantiate shell.nix > /dev/null 2>err; then exit 1; fi
grep -q 'Choose either venv or mamba' err
sed -i 's/mamba = true/mamba = false/; s/# runlog =/runlog =/' shell.nix
nix-shell --run 'python -m venv .venv'
echo 'print("log test")' > demo.py
nix-shell --run 'set -e
  test "$VIRTUAL_ENV" = "$PWD/.venv"
  runlog demo.py
  grep -Fxq "log test" logs/demo_*.log'
echo 'mkenv checks passed'
