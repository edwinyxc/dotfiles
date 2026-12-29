# NixOS dotfiles

The minimal profiles are command-line systems. Each includes Tailscale, tmux,
Codex CLI, Git, Vim, ripgrep and GNU Make. Host-specific hardware and networking
live in `hosts/`. Shared settings live in `system/` and `home/`.

| Machine | Minimal | With extra tools |
| --- | --- | --- |
| NixOS on WSL2 | `wsl` | `wsl-full` |
| Framework 11th gen | `FW-i11` | `FW-i11-full` (includes the GNOME desktop) |
| farmz | `farmz` | `farmz-full` |

The full profiles add TeX Live, development tools, Vim plugins, shell utilities
and tmux plugins. Use the full Framework profile to retain its graphical desktop.

## Build and switch

From the repository root, run `make check` to evaluate all profiles. Choose the
profile for this machine explicitly. For example, on WSL2 run

```sh
make build HOST=wsl
make switch HOST=wsl
```

On the Framework laptop, run `make framework` to switch to `FW-i11-full` with GNOME.
Use `make framework-minimal` only for a command-line system without a desktop.

`make wsl` and `make farmz` select their minimal profiles. Use
`make switch HOST=wsl-full` for the larger WSL environment.

To revert the last switch, run `sudo nixos-rebuild switch --rollback`.
Rebuild commands use the pinned inputs in `flake.lock`.

## First boot

- When NixOS boots, systemd starts `tailscaled` and `tmux-server`. On WSL this
  happens when the distribution starts. On a new device, run `sudo tailscale up`
  once to sign in. The repository contains no Tailscale auth key.
- Attach as `ed` with `tmux attach`. Rebuilding leaves running sessions alone.
  When no snapshot exists the server creates `main`. If you close every
  session, use `tmux new -As main` to create one again.
- Run `codex --version` and `codex login` if needed. The x86-64 Linux CLI is
  pinned in `system/codex.nix`. Update its version and npm distribution
  integrity hash together. It does not require a global npm install.
- Check services with `systemctl status tailscaled tmux-server`. Use
  `tailscale status` to verify connectivity and `tmux ls` to see sessions.

## tmux persistence

Every profile uses the same systemd units. `tmux-save.timer` saves changed
layouts every minute even with no clients attached. `tmux-server` also saves
before an orderly stop and restores on startup. Forced WSL shutdown or power
loss can skip the last save. Run `tmux-state save` before shutting down if
you need the latest changes. An empty server keeps the last nonempty snapshot.

- **Save** with prefix + Ctrl-s. **Restore missing sessions** with prefix +
  Ctrl-r or `tmux-state restore`. Existing sessions are skipped in full.
- Snapshots under `~/.local/state/tmux/` contain directories, window names,
  layout, focus, zoom and identifiable foreground Codex thread IDs. Up to
  20 earlier versions are kept. Use `tmux-state restore /path/to/saved-N.json`
  for a previous version. No terminal text or command history is captured.
- After a reboot, panes start fresh shells. A locally identifiable Codex
  thread reopens with `codex resume <UUID>` in its directory. Missing
  directories fall back to home without launching Codex. Running tasks,
  unsaved editor buffers and SSH connections cannot be reconstructed.
- Import missing sessions from old Resurrect files with `tmux-state import`
  (defaults to `~/.tmux/resurrect/last`) or `tmux-state import /path/to/file`.
  This reads layout and directories only. Old backups are left in place.
- If startup restore fails, automatic saves pause. Inspect
  `journalctl -b -u tmux-server -u tmux-save`, recover any missing sessions,
  then run `tmux-state save` to accept the current layout and resume saving.
  Check scheduling with `systemctl list-timers tmux-save.timer`.

Run `tests/tmux-state.sh` as the regular user to exercise cold starts in an
isolated systemd user service. It accepts a built NixOS system path as its
optional argument and uses a temporary home and socket.
