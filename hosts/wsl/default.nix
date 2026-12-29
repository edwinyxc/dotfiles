{ pkgs, username, full, ... }:

{
  wsl = {
    enable = true;
    defaultUser = username;
    # The WSL-generated wsl-mnt-guard.service invokes this absolute path.
    extraBin = [ { src = "${pkgs.coreutils}/bin/true"; } ];
  };
  networking.hostName = "FARMWSL";

  programs.nix-ld = {
    enable = full;
    libraries = with pkgs; [
      glib zlib libGL fontconfig xorg.libX11 libxkbcommon freetype dbus
    ];
  };

  system.stateVersion = "23.11";
}
