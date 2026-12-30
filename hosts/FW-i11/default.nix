# Framework intel 11th Gen Framework
{ config, pkgs, username, ... }:
{
  imports = [
    ./hardware-configuration.nix
  ]; 

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "FARMFW"; # Define your hostname.
  # Allow the workstation WSL key on this laptop only.
  users.users.${username}.openssh.authorizedKeys.keyFiles = [ ./authorized_keys ];

  # Enable networking
  networking.networkmanager.enable = true;

  console.useXkbConfig = true;

  #services.xserver.xkb.options = "ctrl:nocaps";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # color mgr
  services.colord.enable = true;

  hardware.bluetooth = {
        enable = true;
        powerOnBoot = false;
        settings.General.Experimental = true; # for gnome-bluetooth percentage
  };


  # Enable sound with pipewire.
  #sound.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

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

  environment.systemPackages = with pkgs; [
      powertop
      parted
      my-custom-scripts.power_now
      my-custom-scripts.charge_percentage
  ];


  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11"; # Did you read the comment? 
}
