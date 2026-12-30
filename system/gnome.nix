{ pkgs, lib, ... }:

let
  terminal = pkgs.alacritty;
  extensions = with pkgs.gnomeExtensions; [
    clipboard-history
    appindicator
    paperwm
    caffeine
  ];
in
{
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.gnome = {
    localsearch.enable = false;
    gnome-remote-desktop.enable = false;
    rygel.enable = false;
  };
  services.flatpak.enable = true;
  # Avoid a conflict with TLP on the Framework.
  services.power-profiles-daemon.enable = false;

  # GNOME already starts IBus. Keep Ice's dictionaries ahead of stock data.
  i18n.inputMethod.ibus.engines = [
    (pkgs.ibus-engines.rime.override {
      rimeDataPkgs = [ pkgs.rime-ice pkgs.rime-data ];
    })
  ];

  programs.dconf.enable = true;
  programs.seahorse.enable = true;
  environment.gnome.excludePackages = [ pkgs.gnome-tour ];

  environment.systemPackages = with pkgs; [
    terminal
    nerd-fonts.symbols-only
    recursive
    gnome-frog
    remmina
    gnome-tweaks
    dconf-editor
    numix-cursor-theme
  ] ++ extensions;

  # The login screen has its own power policy, independent of the user session.
  programs.dconf.profiles.gdm.databases = [
    { settings."org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-type = "nothing"; }
  ];

  programs.dconf.profiles.user.databases = [
    {
      settings = with lib.gvariant; {
        "org/gnome/mutter".experimental-features = [ "scale-monitor-framebuffer" ];
        "org/gnome/desktop/peripherals/mouse".accel-profile = "flat";
        "org/gnome/desktop/peripherals/touchpad" = {
          tap-to-click = true;
          tap-and-drag = false;
          speed = 0.16831517509727634;
        };
        "org/gnome/desktop/privacy".remember-recent-files = false;
        "org/gnome/desktop/interface" = {
          monospace-font-name = "BlexMono Nerd Font Medium 9";
          cursor-theme = "Numix-Cursor";
          cursor-size = mkInt32 18;
          icon-theme = "Adwaita";
          gtk-theme = "Adwaita";
        };
        "org/gnome/shell/keybindings".show-screen-recording-ui = [ "<Shift><Super>s" ];
        "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
        ];
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
          binding = "<Super>t";
          command = lib.getExe terminal;
          name = "Open Terminal";
        };
        "org/gnome/settings-daemon/plugins/power" = {
          ambient-enabled = false;
          idle-dim = false;
          sleep-inactive-ac-type = "nothing";
        };
        "org/gnome/desktop/peripherals/keyboard" = {
          delay = mkUint32 200;
          repeat-interval = mkUint32 20;
        };
        "org/gnome/shell".enabled-extensions = map (ext: ext.extensionUuid) extensions;
      };
    }
  ];
}
