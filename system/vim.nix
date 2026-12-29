{ pkgs, lib, full, ... }:

let
  editor = if full then pkgs.vim-full else pkgs.vim;
  vim = editor.customize {
    name = "vim";
    vimrcConfig = {
      customRC = builtins.readFile ./vimrc
        + lib.optionalString full (builtins.readFile ./vim-full.vim);
      packages.ed = {
        start = lib.optionals full (with pkgs.vimPlugins; [
          fzf-vim
          vimtex
          clever-f-vim
          vim-easy-align
          ale
          vim-python-pep8-indent
        ]);
        opt = [ ];
      };
    };
  };
in
{
  environment.variables.EDITOR = "vim";
  environment.systemPackages = [ vim ] ++ lib.optionals full [
    pkgs.statix
    pkgs.python311Packages.ruff
  ];
}
