{ pkgs, lib, ... }:

let
  terminal = pkgs.alacritty;
in
{
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.flatpak.enable = true;
  # Avoid a conflict with TLP on the Framework.
  services.power-profiles-daemon.enable = false;

  programs.dconf.enable = true;
  programs.seahorse.enable = true;
  environment.gnome.excludePackages = [ pkgs.gnome-tour ];

  environment.systemPackages = with pkgs; [
    terminal
    cheese
    gnome-music
    nerd-fonts.symbols-only
    recursive
    gnome-frog
    remmina
    gedit
    gnome-calculator
    gnome-calendar
    gnome-system-monitor
    gnome-tweaks
    dconf-editor
  ] ++ (with pkgs.gnomeExtensions; [
    clipboard-history
    user-themes
    numix-cursor-theme
    caffeine
    paperwm
    appindicator
  ]);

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
          monospace-font-name = "BlexMono Nerd Font Medium:size=9";
          cursor-theme = "Numix-Cursor";
          cursor-size = mkInt32 18;
          icon-theme = "Adwaita";
          gtk-theme = "Adwaita";
        };
        "org/gnome/shell/keybindings".show-screen-recording-ui = [ "<Shift><Super>s" ];
        "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
        ];
        "org.gnome.desktop.wm.keybindings" = {
          show-desktop = [ "<Super>d" ];
          switch-to-workspace-1 = [ "<Shift><Super>1" ];
          switch-to-workspace-2 = [ "<Shift><Super>2" ];
          switch-to-workspace-3 = [ "<Shift><Super>3" ];
          switch-to-workspace-4 = [ "<Shift><Super>4" ];
          move-to-workspace-1 = [ "<Shift><Super>1" ];
          move-to-workspace-2 = [ "<Shift><Super>2" ];
          move-to-workspace-3 = [ "<Shift><Super>3" ];
          move-to-workspace-4 = [ "<Shift><Super>4" ];
          move-to-workspace-left = [ "<Shift><Control><Super>Left" ];
          move-to-workspace-right = [ "<Shift><Control><Super>Right" ];
          switch-to-workspace-left = [ "<Control><Super>Left" ];
          switch-to-workspace-right = [ "<Control><Super>Right" ];
        };
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
          binding = "<Super>t";
          command = lib.getExe terminal;
          name = "Open Terminal";
        };
        "org/gnome/settings-daemon/plugins/power" = {
          ambient-enabled = false;
          idle-dim = false;
        };
        "org/gnome/desktop/peripherals/keyboard" = {
          delay = mkInt32 200;
          repeat-interval = mkInt32 20;
        };
        "org/gnome/shell".enabled-extensions = [
          "user-theme@gnome-shell-extensions.gcampax.github.com"
          "clipboard-history@alexsaveau.dev"
          "appindicatorsupport@rgcjonas.gmail.com"
          "paperwm@paperwm.github.com"
          "caffeine@patapon.info"
        ];
        "org/gnome/shell/extensions/user-theme".name = "";
      };
    }
  ];
}
