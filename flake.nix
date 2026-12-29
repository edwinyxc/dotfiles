{
  description = "Edwin's NixOS systems";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    NixOS-WSL = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    vimPlugins_outline-nvim = {
      url = "github:hedyhli/outline.nvim";
      flake = false;
    };
    vimPlugins_fzf-mru-vim = {
      url = "github:pbogut/fzf-mru.vim";
      flake = false;
    };
    dse-typewriter-font = {
      url = "github:dse/dse-typewriter-font";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    firefox-gnome-theme = {
      url = "github:rafaelmardojai/firefox-gnome-theme";
      flake = false;
    };
  };

  outputs = inputs@{ nixpkgs, home-manager, ... }:
    let
      username = "ed";
      mkHost = host: full:
        let
          desktop = full && host == "FW-i11";
          args = { inherit inputs username full desktop; };
        in
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = args;
          modules = [
            (./hosts + "/${host}")
            ./system
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = args;
                users.${username} = import ./home;
              };
            }
          ]
          ++ nixpkgs.lib.optional (host == "wsl") inputs.NixOS-WSL.nixosModules.wsl
          ++ nixpkgs.lib.optional (host == "FW-i11") ./overlays
          ++ nixpkgs.lib.optional (host == "FW-i11")
            inputs.nixos-hardware.nixosModules.framework-11th-gen-intel
          ++ nixpkgs.lib.optional full ./system/extras.nix
          ++ nixpkgs.lib.optional (full && host != "wsl") ./system/fonts.nix
          ++ nixpkgs.lib.optionals desktop [
            ./system/desktop.nix
            ./system/firefox.nix
            inputs.dms.nixosModules.dankMaterialShell
          ];
        };
    in
    {
      nixosConfigurations = {
        wsl = mkHost "wsl" false;
        FW-i11 = mkHost "FW-i11" false;
        farmz = mkHost "farmz" false;

        wsl-full = mkHost "wsl" true;
        FW-i11-full = mkHost "FW-i11" true;
        farmz-full = mkHost "farmz" true;
      };
    };
}
