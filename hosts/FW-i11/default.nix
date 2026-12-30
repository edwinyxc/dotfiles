# Framework Laptop 13 (11th Gen Intel)
{ pkgs, username, ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "FARMFW";
  # Allow the workstation WSL key on this laptop only.
  users.users.${username}.openssh.authorizedKeys.keyFiles = [ ./authorized_keys ];

  networking.networkmanager.enable = true;
  console.useXkbConfig = true;

  # Keep these enabled in the minimal profile too.
  hardware.graphics.enable = true;
  services.fwupd.enable = true;
  services.thermald.enable = true;
  services.printing.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
    settings.General.Experimental = true; # Bluetooth battery percentage
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # The HDMI Expansion Card uses usbhid, which TLP excludes by default.
  services.tlp.settings.USB_ALLOWLIST = "32ac:0002";

  # Let GNOME handle idle time by power source. logind's idle timer is global.
  services.logind.settings.Login = {
    IdleAction = "ignore";
    HandleLidSwitchExternalPower = "lock";
    HandleLidSwitch = "suspend-then-hibernate";
    HandlePowerKey = "suspend-then-hibernate";
  };

  # Use the kernel's default suspend mode (s2idle on BIOS 03.19).
  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "2h";
    HibernateOnACPower = false;
  };

  environment.systemPackages =
    let
      battery = pkgs.callPackage ./battery-tools.nix { };
    in
    [
      pkgs.powertop
      pkgs.parted
      battery.power_now
      battery.charge_percentage
    ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11"; # Did you read the comment? 
}
