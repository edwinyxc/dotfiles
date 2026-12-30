{ config, pkgs, lib, username, full, ... }:

let
  home = config.users.users.${username}.home;
  tmux = "${config.programs.tmux.package}/bin/tmux";
  state = pkgs.writeShellScriptBin "tmux-state" ''
    export TMUX_STATE_BIN=${tmux}
    exec ${pkgs.python3Minimal}/bin/python3 -I ${./tmux-state.py} "$@"
  '';
  command = "${state}/bin/tmux-state";
  environment = {
    HOME = home;
    SHELL = "/run/current-system/sw/bin/bash";
  };
in
{
  environment.systemPackages = [ state ];

  programs.tmux = {
    enable = true;
    secureSocket = false;
    terminal = "tmux-256color";
    keyMode = "vi";
    baseIndex = 1;
    escapeTime = 0;
    historyLimit = 10000;
    plugins = lib.optionals full (with pkgs.tmuxPlugins; [
      better-mouse-mode
    ]);
    extraConfig = ''
      set -g mouse on
      set -s set-clipboard external
      bind -T copy-mode-vi y send-keys -X copy-selection-and-cancel
      bind -T copy-mode-vi MouseDragEnd1Pane send-keys -X copy-selection-and-cancel
      set -g renumber-windows on
      bind c new-window -c "#{pane_current_path}"
      bind v split-window -h -c "#{pane_current_path}"
      bind s split-window -v -c "#{pane_current_path}"
      bind k select-pane -U
      bind j select-pane -D
      bind h select-pane -L
      bind l select-pane -R
      bind C-s run-shell -b "${command} save && ${tmux} display-message 'tmux snapshot saved'"
      bind C-r run-shell -b "${command} restore && ${tmux} display-message 'Restored missing sessions'"
    '';
  };

  systemd.services.tmux-server = {
    description = "Persistent tmux server for ${username}";
    wantedBy = [ "multi-user.target" ];
    after = [ "local-fs.target" ];
    # better-mouse-mode runs before any login shell sets PATH.
    path = lib.optionals full [ pkgs.bash pkgs.gawk config.programs.tmux.package ];
    # Never terminate attached shells during a configuration switch.
    restartIfChanged = false;
    inherit environment;
    serviceConfig = {
      Type = "simple";
      User = username;
      WorkingDirectory = home;
      # Leave an existing, independently started server alone.
      ExecCondition = "${pkgs.writeShellScript "tmux-check" ''
        if ${tmux} -N list-sessions >/dev/null 2>&1; then exit 1; fi
      ''}";
      ExecStart = "${tmux} -D -f /etc/tmux.conf";
      ExecStartPost = "${command} boot";
      ExecStop = "-${command} autosave";
      Restart = "on-failure";
      RestartSec = 3;
    };
  };

  systemd.services.tmux-save = {
    description = "Save the tmux layout for ${username}";
    after = [ "tmux-server.service" ];
    inherit environment;
    serviceConfig = {
      Type = "oneshot";
      User = username;
      WorkingDirectory = home;
      ExecStart = "${command} autosave";
    };
  };

  systemd.timers.tmux-save = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "1min";
      OnUnitActiveSec = "1min";
      AccuracySec = "1s";
    };
  };
}
