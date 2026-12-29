{ pkgs, lib, full, ... }:

{
  programs.bash = {
    enable = true;
    enableCompletion = true;
    historySize = 10000;
    sessionVariables.PROMPT_COMMAND = "history -a";
    initExtra = lib.optionalString full ''export PATH="$PATH:$HOME/.npm-global/bin"'';
    shellAliases = {
      tmux = "tmux -u";
      vi = "vim";
    } // lib.optionalAttrs full {
      ip = "ip --color=auto";
    };
  };

  home.packages = lib.optionals full (with pkgs; [
    eza fd file httpie procs cheat jq wl-clipboard
    tree-sitter universal-ctags
  ]);
  programs.fzf = {
    enable = full;
    # Keep Readline's Ctrl-R, Ctrl-T and Alt-C on every host.
    enableBashIntegration = false;
  };
  programs.dircolors.enable = full;
  programs.direnv = {
    enable = full;
    nix-direnv.enable = full;
  };
}
