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
      ".." = "cd ..";
    } // lib.optionalAttrs full {
      sl = "eza";
      ls = "eza";
      l = "eza -l";
      la = "eza -la";
      tree = "eza --tree";
      ip = "ip --color=auto";
    };
  };

  home.packages = lib.optionals full (with pkgs; [
    bat eza lsd fd file broot httpie procs cheat jq wl-clipboard
    tree-sitter curl universal-ctags
  ]);
  programs.fzf.enable = full;
  programs.dircolors.enable = full;
  programs.direnv = {
    enable = full;
    nix-direnv.enable = full;
  };
}
