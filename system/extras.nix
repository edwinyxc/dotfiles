{ pkgs, ... }:

{
  imports = [ ./vim.nix ];
  environment.systemPackages = with pkgs; [
    wget curl unzip ouch usbutils pciutils nettools
    bat clang meson ninja man-pages tree zip
    neofetch tealdeer gitui gitg nodePackages.npm yarn rustup
    manix toybox dict pandoc
  ];
  environment.etc."dict.conf".text = "server dict.org";
  environment.pathsToLink = [ "/share/applications" "/share/xdg-desktop-portal" ];
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  services.xserver = {
    xkb = {
      layout = "us";
      options = "ctrl:nocaps";
    };
    autoRepeatDelay = 200;
    autoRepeatInterval = 30;
  };
  console = {
    useXkbConfig = true;
    earlySetup = true;
    packages = [ pkgs.terminus_font ];
    font = "${pkgs.terminus_font}/share/consolefonts/ter-v32b.psf.gz";
  };
}
