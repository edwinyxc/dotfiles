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
- Attach as `ed` with `tmux attach`. A fresh boot creates `main`. Use
  `tmux new -As main` to recreate it if all sessions were closed. Rebuilding
  leaves running sessions alone. The minimal profile does not restore processes
  after shutdown.
- Run `codex --version` and `codex login` if needed. The x86-64 Linux CLI is
  pinned in `system/codex.nix`. Update its version and npm distribution
  integrity hash together. It does not require a global npm install.
- Check services with `systemctl status tailscaled tmux-server`. Use
  `tailscale status` to verify connectivity and `tmux ls` to see sessions.
