#!/usr/bin/env bash
# Run as the regular user with a built NixOS system path (defaults to the live one).
set -euo pipefail
system=${1:-/run/current-system}
tmux=$system/sw/bin/tmux
state=$system/sw/bin/tmux-state
root=$(mktemp -d -t tmux-state-test.XXXXXXXX)
unit=tmux-state-test-${root##*.}
unset TMUX TMUX_PANE
export HOME=$root TMUX_TMPDIR=$root
cd "$root"
trap 'systemctl --user stop "$unit" 2>/dev/null || true' EXIT

boot() {
    systemd-run --user --quiet --collect --unit="$unit" --working-directory="$root" \
        --setenv=HOME="$root" --setenv=TMUX_TMPDIR="$root" \
        --setenv=SHELL=/run/current-system/sw/bin/bash \
        -p "ExecStartPost=$state boot" -p "ExecStop=$state autosave" \
        "$tmux" -D -f "$system/etc/tmux.conf"
    test "$("$tmux" -N display-message -p '#{pid}')" = \
        "$(systemctl --user show "$unit" -p MainPID --value)"
}

panes() {
    "$tmux" -N list-panes -a -F \
        '#S:#I.#P #{window_active} #{pane_active} #{window_zoomed_flag} #{pane_current_path} #{pane_width}x#{pane_height}' | sort
}

boot
mkdir 'work space#S;'
"$tmux" -N split-window -dh -c "$root/work space##S\;"
"$tmux" -N split-window -dv -t main:1.1
"$tmux" -N resize-pane -Z -t main:1.3
"$tmux" -N new-window -d -t main:3 -n 'test window'
"$tmux" -N resize-window -t main:3 -x 127 -y 37
"$tmux" -N new-session -d -s 0
"$state" autosave
last=$root/.local/state/tmux/latest.json
test "$(stat -c %a "$last")" = 600
"$tmux" -N new-window -d -t 0:2 -n 'saved at stop'
panes > before
systemctl --user stop "$unit"

for round in 1 2 3; do
    boot
    "$state" restore
    panes > after
    diff -u before after
    test "$("$tmux" -N display-message -p -t 0:2 '#W')" = 'saved at stop'
    systemctl --user stop "$unit"
done

printf 'invalid\n' > "$last"
boot
"$tmux" -N has-session -t main
test -e "$root/.local/state/tmux/restore-failed"
if "$state" autosave 2>/dev/null; then exit 1; fi
test "$(cat "$last")" = invalid
"$state" save
test ! -e "$root/.local/state/tmux/restore-failed"
systemctl --user stop "$unit"
trap - EXIT
echo "Passed. Isolated test files in $root"
