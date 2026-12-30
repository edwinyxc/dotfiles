{ desktop, lib, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    wget unzip usbutils pciutils nettools
    bat clang man-pages tree zip
    tealdeer gitg
    dict pandoc
  ];
  environment.etc."dict.conf".text = "server dict.org";
  environment.pathsToLink = [ "/share/applications" "/share/xdg-desktop-portal" ];

  # GNOME uses gcr-ssh-agent. Keep GnuPG on the non-desktop full profiles.
  programs.gnupg.agent = lib.mkIf (!desktop) {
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
