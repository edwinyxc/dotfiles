{ pkgs, username, ... }:

{
  imports = [ ./tmux.nix ./vim.nix ];

  time.timeZone = "Australia/Sydney";
  i18n.defaultLocale = "en_AU.UTF-8";

  users.users.${username} = {
    isNormalUser = true;
    description = "Edwin";
    extraGroups = [ "networkmanager" "wheel" "video" ];
    openssh.authorizedKeys.keyFiles = [ ./authorized_keys ];
  };

  environment.systemPackages = with pkgs; [
    (callPackage ./codex.nix { })
    git
    gnumake
    ripgrep
  ];

  # Otherwise Bash inherits NixOS's default "l" alias after removing the eza mapping.
  programs.bash.shellAliases.l = null;

  networking.firewall.enable = true;
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # The NixOS module enables tailscaled at multi-user.target.
  services.tailscale = {
    enable = true;
    openFirewall = true;
    useRoutingFeatures = "client";
  };

  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
    settings = {
      auto-optimise-store = true;
      keep-outputs = true;
      keep-derivations = true;
      trusted-users = [ "root" username ];
      experimental-features = [ "nix-command" "flakes" ];
    };
  };

  nixpkgs.config.allowUnfree = true;
}
