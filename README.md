# NixOS dotfiles

The minimal profiles are command-line systems. Each includes Tailscale, tmux,
Codex CLI, Git, Vim, ripgrep and GNU Make. Host-specific hardware and networking
live in `hosts/`. Shared settings live in `system/` and `home/`.

| Machine | Minimal | With extra tools |
| --- | --- | --- |
| NixOS on WSL2 | `wsl` | `wsl-full` |
| Framework 11th gen | `FW-i11` | `FW-i11-full` (includes the GNOME desktop) |
| farmz | `farmz` | `farmz-full` |

The full profiles add development tools, Vim plugins, shell utilities and
tmux plugins. Use the full Framework profile to retain its graphical desktop.

For LaTeX projects, add `pkgs.texliveFull` to the project's `mkShell` packages
and use `nix develop`. For a one-off session, run `nix shell nixpkgs#texliveFull`.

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

## Project environments

Install the standalone generator once from this checkout with
`nix profile add .#mkenv`. To try it without installing, run
`nix run .#mkenv -- ~/work/example`.

```sh
mkenv ~/work/example
cd ~/work/example
nix-shell
fhs ./program
```

`mkenv` without a path writes into the current directory. It checks all four
targets before writing and refuses to replace files. The project uses the
machine's `<nixpkgs>` and needs no Git checkout or link back to these dotfiles.
For direnv, inspect `.envrc` and `shell.nix` before running `direnv allow`.

Use `fhs` for an interactive FHS shell or `fhs COMMAND ...` for one command.
Use `nix-ld ./program` for a single dynamically linked Linux executable.
Neither requires changing the machine's loader. FHS exposes your files and
is not a security boundary.

Uncomment the switches you need in `shell.nix`, then re-enter the shell.
No Python packages are installed automatically.

- **venv** — run `python -m venv .venv` once and re-enter to activate it.
- **mamba** — run `fhs micromamba create -y -n dev -c conda-forge python=3.11 pip`
  once. Subsequent `fhs` commands activate this project's `.mamba/envs/dev`.
  Choose one of venv and mamba. Install packages explicitly inside the
  activated environment with `python -m pip install -r requirements.txt`.
- **cuda** — expose the WSL GPU driver in `fhs` for prebuilt wheels.
  **toolkit** also adds the CUDA 12 toolkit for compilation.
- **runlog** — use `runlog train.py` or `fhs runlog train.py` for Micromamba.
  Output goes to `logs/` and the terminal. For long runs enter the shell
  inside a tmux pane, then detach the client.

Run `tests/mkenv.sh` to check the generator in a temporary directory.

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

## Vim

The minimal profiles install stock Vim. Home Manager links `system/vimrc`
to `~/.vimrc`. On another Linux machine you can copy that single file to
`~/.vimrc` or try it with `vim -u /path/to/vimrc`. No plugins are required.
The full profiles use a Nix wrapper that appends `system/vim-full.vim` to
the same file. Neither profile sources project-local vimrc files.

### Copying between applications

- Vim keeps ordinary yanks, deletes and puts local. Use `"+yy` for a line
  or `"+y` on a visual selection to copy out.
- Inside tmux, explicit copies update its buffer and request an OSC 52
  clipboard write from the attached terminal. For terminal text use
  Ctrl-b, `[`, Space, move, then `y`. Ctrl-b, `]` pastes the tmux buffer.
- Outside tmux, Vim uses native clipboard support when built in. The
  minimal terminal Vim sends OSC 52 directly. The terminal must allow
  clipboard writes. Use the terminal paste shortcut (Ctrl-Shift-V in
  Windows Terminal) to paste external text into Vim insert mode or Codex.
  The OSC 52 provider does not read the system clipboard.

### Working with file lists

Pipe newline-separated paths to Vim. For example, list the C files containing
a symbol in the current project.

```sh
rg -l -w 'old_name' -g '*.c' . | vim -
```

Edit the list as ordinary text, delete any unwanted paths, then use
`:FileList | copen` to inspect the selection. `:FileList` accepts a range
such as `:'<,'>FileList`, ignores empty lines and keeps the first occurrence
of each path. Relative paths are resolved from Vim's working directory.
Spaces are literal. Filenames containing newlines are unsupported.

Run `:cfdo %s/\<old_name\>/new_name/ge` to change the selected buffers.
Inspect them before running `:cfdo update` to write modified files.
You can also start in Vim with `:FindFile *.c | copen`. Both commands create
a new quickfix list, so `:colder` returns to the previous one.

### Navigation

| Keys | Action |
| --- | --- |
| Space f | Start `:find` with native path completion |
| Space b | List buffers, then switch by number or partial name |
| Space g | Start `:grep!` for the global quickfix list |
| Space l | Start `:lgrep!` for the current window's location list |
| [q / ]q / =q | Previous, next, open quickfix |
| [l / ]l / =l | Previous, next, open the location list |
| Space j / Space r | Show jumps or browse recent files without replacing search results |
| Ctrl-O / Ctrl-I | Go back or forward in the jump list |
| Space Space | Switch to the alternate buffer |
| Space . | Set the window's working directory to the current file's directory |

Search uses ripgrep when installed, then recursive system grep. With neither
available, use Vim's own pattern and file glob syntax, e.g. `:grep! needle **/*.c`.
In a large tree with ripgrep or grep, specify a scope such as `:grep! -w kmalloc drivers/net/`.
Use `:lgrep! -w kmalloc mm/` for a second search without disturbing the first.
`:colder` and `:cnewer` revisit previous searches. Vim writes persistent
undo history under `~/.vim/undo/`.

Full profiles retain clever-f, EasyAlign, Python indentation, ALE and
fzf.vim. Use `:Files`, `:Buffers`, `:Rg` or `:History` (Space F) for fuzzy
search. `:MakeTags` regenerates the current directory's tags file on demand.
ALE shows Ruff and Statix diagnostics without LSP or replacing location lists.
Run `:ALEFix` to explicitly fix and format Python. Saving preserves alignment.

Run `tests/vim.sh` on a minimal profile or `tests/vim.sh vim full` on a full
profile to exercise the mappings in a temporary project.
