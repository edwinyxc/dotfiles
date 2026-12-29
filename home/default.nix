{ config, pkgs, lib, username, full, desktop, ... }:

{
  imports = [ ./bash.nix ] ++ lib.optional desktop ./desktop;
  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "23.11";
    packages = lib.optional full pkgs.texliveFull;
    file.".vimrc" = lib.mkIf (!full) {
      source = ../system/vimrc;
    };
    file.".npmrc" = lib.mkIf full {
      text = "prefix=${config.home.homeDirectory}/.npm-global\n";
    };
  };

  programs = {
    home-manager.enable = true;
    feh.enable = desktop;
    git = {
      enable = true;
      package = if full then pkgs.gitFull else pkgs.git;
      settings = {
        user = {
          name = "edwinyxc";
          email = "edwinyxc@outlook.com";
        };
        core.editor = "vim";
        credential.helper = "cache";
      };
    };
  };
}
