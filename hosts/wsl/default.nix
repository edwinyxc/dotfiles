{ pkgs, username, full, ... }:

{
  wsl = {
    enable = true;
    defaultUser = username;
  };
  networking.hostName = "FARMWSL";

  programs.nix-ld = {
    enable = full;
    libraries = with pkgs; [
      glib zlib libGL fontconfig libx11 libxkbcommon freetype dbus
    ];
  };

  system.stateVersion = "23.11";
}
