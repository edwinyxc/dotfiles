{ config, pkgs, lib, username, full, ... }:

let
  home = config.users.users.${username}.home;
  tmux = "${config.programs.tmux.package}/bin/tmux";
  bootConfig = pkgs.writeText "tmux-boot.conf" ''
    source-file /etc/tmux.conf
    new-session -d -s main
  '';
in
{
  programs.tmux = {
    enable = true;
    # The boot service and interactive shells must use the same socket.
    secureSocket = false;
    terminal = "tmux-256color";
    keyMode = "vi";
    baseIndex = 1;
    escapeTime = 0;
    historyLimit = 10000;
    plugins = lib.optionals full (with pkgs.tmuxPlugins; [
      resurrect continuum yank better-mouse-mode
    ]);
    extraConfig = ''
      set -g mouse on
      set -g renumber-windows on
      bind c new-window -c "#{pane_current_path}"
      bind v split-window -h -c "#{pane_current_path}"
      bind s split-window -v -c "#{pane_current_path}"
      bind k select-pane -U
      bind j select-pane -D
      bind h select-pane -L
      bind l select-pane -R
    '' + lib.optionalString full ''
      set -g @resurrect-strategy-vim 'session'
      set -g @resurrect-strategy-nvim 'session'
      set -g @resurrect-capture-pane-contents 'on'
      set -g @continuum-restore 'on'
      set -g @continuum-save-interval '5'
    '';
  };

  systemd.services.tmux-server = {
    description = "Persistent tmux server for ${username}";
    wantedBy = [ "multi-user.target" ];
    after = [ "local-fs.target" ];
    # Never terminate attached shells during a configuration switch.
    restartIfChanged = false;
    environment = {
      HOME = home;
      SHELL = "/run/current-system/sw/bin/bash";
    };
    serviceConfig = {
      Type = "simple";
      User = username;
      WorkingDirectory = home;
      # Leave an existing, independently started server alone.
      ExecCondition = "${pkgs.writeShellScript "tmux-check" ''
        if ${tmux} list-sessions >/dev/null 2>&1; then exit 1; fi
      ''}";
      ExecStart = "${tmux} -D -f ${bootConfig}";
      Restart = "on-failure";
      RestartSec = 3;
    };
  };
}
