{ pkgs, full, ... }:

let
  fullVim = pkgs.vim-full.customize {
    name = "vim";
    vimrcConfig = {
      customRC = builtins.readFile ./vimrc + builtins.readFile ./vim-full.vim;
      packages.ed = {
        start = with pkgs.vimPlugins; [
          fzf-vim
          vimtex
          clever-f-vim
          vim-easy-align
          ale
          vim-python-pep8-indent
        ];
        opt = [ ];
      };
    };
  };
in
{
  environment.variables.EDITOR = "vim";
  environment.systemPackages = if !full then [ pkgs.vim ] else [
    fullVim
    pkgs.statix
    pkgs.python311Packages.ruff
  ];
}
