{ pkgs, ... }:

{
  imports = [ ./gnome.nix ];

  environment.systemPackages = with pkgs; [
    alacritty
    ungoogled-chromium
    libreoffice
    p3x-onenote
    pinta
    plantuml-c4
    thunderbird
  ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-wlr
      xdg-desktop-portal-gtk
    ];
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    NOTES_DIR = "$HOME/OneDrive/notes";
  };

  environment.etc."alacritty.toml".text = ''
    [font]
    size=14

    [scrolling]
    history = 10000
    multiplier = 3

    [selection]
    save_to_clipboard = true
  '';
}
