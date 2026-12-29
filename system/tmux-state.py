"""Private, command-free snapshots for the local NixOS tmux server."""
import fcntl
import json
import os
from pathlib import Path
import re
import shlex
import subprocess
import sys
import tempfile
import time

HOME = Path.home()
STATE = HOME / ".local/state/tmux"
LAST = STATE / "latest.json"
BLOCKED = STATE / "restore-failed"
UUID = r"[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}"
BASH = "/run/current-system/sw/bin/bash"
CODEX = "/run/current-system/sw/bin/codex"


def tmux(*args):
    return subprocess.check_output(
        [os.environ["TMUX_STATE_BIN"], "-N", *args], text=True, timeout=10
    ).rstrip("\n")


def threads():
    # Only the foreground job on the pane's tty. Never read transcripts or argv.
    result = {}
    for proc in Path("/proc").glob("[0-9]*"):
        try:
            if proc.stat().st_uid != os.getuid() or (proc / "comm").read_text().strip() != "codex":
                continue
            stat = (proc / "stat").read_text().rsplit(")", 1)[1].split()
            if stat[2] != stat[5]:  # pgrp != tpgid
                continue
            tty = os.readlink(proc / "fd/0")
            for fd in (proc / "fd").iterdir():
                try:
                    match = re.fullmatch(r"rollout-.*-(" + UUID + r")\.jsonl", fd.readlink().name)
                except OSError:
                    continue
                if match:
                    result.setdefault(tty, set()).add(match[1])
        except OSError:
            continue
    return {tty: next(iter(ids)) for tty, ids in result.items() if len(ids) == 1}


def literal(value):
    # tmux parses trailing command separators even with an argv array.
    return value[:-1] + r"\;" if value.endswith(";") else value


def formatted(value):
    # -c, -s and rename-window expand tmux formats, including #(...).
    return literal(value.replace("#", "##"))


def capture():
    fields = ("session_name window_index window_name automatic-rename window_width "
              "window_height window_layout window_active window_zoomed_flag "
              "pane_current_path pane_active pane_tty")
    fmt = "\t".join("#{" + f + "}" for f in fields.split())
    lines = tmux("list-panes", "-a", "-F", fmt).splitlines()
    ids = threads()
    windows = {}
    for line in lines:
        session, index, name, auto, width, height, layout, active, zoom, cwd, focus, tty = line.split("\t")
        win = windows.setdefault((session, index), dict(
            session=session, index=index, name=name if auto in ("0", "off") else None,
            width=width, height=height, layout=layout, active=active == "1",
            zoom=zoom == "1", panes=[]))
        win["panes"].append(dict(cwd=cwd, active=focus == "1",
                                 thread=ids.get(tty)))
    return list(windows.values())


def save(manual):
    if BLOCKED.exists() and not manual:
        sys.exit("Automatic saves paused after a restore error. Check panes and run tmux-state save.")
    windows = capture()
    if not windows:
        return
    data = json.dumps(dict(version=1, windows=windows), ensure_ascii=False, indent=2) + "\n"
    if not LAST.exists() or LAST.read_bytes() != data.encode():
        with tempfile.NamedTemporaryFile(dir=STATE, delete=False) as tmp:
            tmp.write(data.encode())
            tmp.flush()
            os.fsync(tmp)
        if LAST.exists():
            os.link(LAST, STATE / f"saved-{time.time_ns()}.json")
        os.replace(tmp.name, LAST)
        for old in sorted(STATE.glob("saved-*.json"))[:-20]:
            old.unlink()
    BLOCKED.unlink(missing_ok=True)


def legacy(path):
    # Import only layout and directories. Ignore saved programs, arguments and scrollback.
    windows, panes = [], {}
    for row in path.read_text().splitlines():
        f = row.split("\t")
        if f[0] == "pane":
            cwd, = shlex.split(f[7][1:])
            panes.setdefault(tuple(f[1:3]), []).append(dict(cwd=cwd, active=f[8] == "1"))
        elif f[0] == "window":
            windows.append(dict(session=f[1], index=f[2], name=f[3][1:] if f[7] == "off" else None,
                                layout=f[6], active=f[4] == "1", zoom="Z" in f[5],
                                panes=panes[tuple(f[1:3])]))
    return windows


def start(args, pane):
    cwd = Path(pane["cwd"])
    cmd = []
    thread = pane.get("thread")
    if not cwd.is_absolute() or not cwd.is_dir():
        print("Missing pane directory. Using home without starting Codex.", file=sys.stderr)
        cwd = HOME
    elif thread and re.fullmatch(UUID, thread):
        cmd = [BASH, "-lc", '"$1" resume "$2"; exec "$0" -l', BASH, CODEX, thread]
    return tmux(*args, "-c", formatted(str(cwd)), "-P", "-F", "#{pane_id}", *cmd)


def restore(windows):
    existing = set(tmux("list-sessions", "-F", "#{session_name}").splitlines())
    created, focus = set(), []
    if not windows:
        raise ValueError("Empty snapshot")
    for w in windows:
        session, index = w["session"], w["index"]
        if session in existing:
            continue
        if not session or any(c in session for c in ".:\n") or not index.isdecimal():
            raise ValueError("Invalid session or window index")
        target = f"={session}:{index}"
        panes = w["panes"]
        if session not in created:
            first = start(["new-session", "-d", "-s", formatted(session), "-x", w.get("width", "160"),
                           "-y", w.get("height", "48")], panes[0])
            created.add(session)
            if tmux("display-message", "-p", "-t", first, "#{window_index}") != index:
                tmux("move-window", "-s", first, "-t", target)
        else:
            first = start(["new-window", "-d", "-t", target], panes[0])
        # Detached windows inherit the first window's size, even if they originally
        # belonged to clients of different sizes. Restore automatic sizing afterwards.
        if "width" in w:
            tmux("resize-window", "-t", first, "-x", w["width"], "-y", w["height"])
            tmux("set-window-option", "-t", first, "-u", "window-size")
        selected = first
        for pane in panes[1:]:
            pid = start(["split-window", "-d", "-f", "-l", "1", "-t", first], pane)
            if pane["active"]:
                selected = pid
        if len(panes) > 1:
            tmux("select-layout", "-t", first, w["layout"])
        if w["name"] is not None:
            tmux("rename-window", "-t", first, "--", formatted(w["name"]))
        tmux("select-pane", "-t", selected)
        if w["zoom"]:
            tmux("resize-pane", "-Z", "-t", selected)
        if w["active"]:
            focus.append(selected)
    for pane in focus:
        tmux("select-window", "-t", pane)


def sessions():
    return tmux("list-sessions", "-F", "#{session_id}")


def main(action=None, path=None):
    os.umask(0o077)
    STATE.mkdir(parents=True, exist_ok=True, mode=0o700)
    STATE.chmod(0o700)
    with (STATE / "lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if action in ("save", "autosave"):
            save(action == "save")
            return
        if action == "import":
            restore(legacy(Path(path) if path else HOME / ".tmux/resurrect/last"))
            return
        if action not in ("boot", "restore"):
            sys.exit("Usage: tmux-state save | restore [snapshot.json] | import [resurrect-file]")
        if action == "boot":
            for _ in range(100):
                try:
                    if sessions():
                        return
                    break
                except subprocess.CalledProcessError:
                    time.sleep(.05)
            if not LAST.exists():
                tmux("new-session", "-d", "-s", "main")
                return
        try:
            snapshot = json.loads((Path(path) if path else LAST).read_text())
            if snapshot["version"] != 1:
                raise ValueError("Unknown snapshot version")
            restore(snapshot["windows"])
        except Exception as error:
            if action != "boot":
                raise
            BLOCKED.touch()
            print(f"Restore failed: {error}. Automatic saves paused.", file=sys.stderr)
            if not sessions():
                tmux("new-session", "-d", "-s", "main")


if __name__ == "__main__":
    main(*sys.argv[1:])
