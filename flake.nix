{
  description = "flake config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake/beta";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    mac-style-plymouth = {
      url = "github:SergioRibera/s4rchiso-plymouth-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    /* hyprland.url = "github:hyprwm/Hyprland";
    hy3 = {
      url = "github:outfoxxed/hy3";
      inputs.hyprland.follows = "hyprland";
    }; */
    /* mikuPlymouth = {
      url = "github:Thang1191/MikuPlymouth";
      inputs.nixpkgs.follows = "nixpkgs";
      }; */
    nixpkgs-2605.url = "github:nixos/nixpkgs/nixos-26.05";
    ytm-player.url = "github:peternaame-boop/ytm-player";
    nixcraft.url = "github:Biaogo/nixcraft";
    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprland-contrib = {
      url = "github:hyprwm/contrib";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
  };

  outputs = { ... }@inputs:
    let
      mkSystem = extraModules: inputs.nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.hostPlatform = "x86_64-linux"; }
          ./configs/shared.nix
        ] ++ extraModules;
      };
    in {
      nixosConfigurations = {
        nixosbtw = mkSystem [
          ./configs/hardware/elitebook_hardware.nix
          ./configs/hardware/elitebook.nix
          ./configs/hardware/laptop.nix
        ];

        vostro = mkSystem [
          ./configs/hardware/hardware_vostro.nix
          ./configs/hardware/laptop.nix
          ./configs/hardware/vostro.nix
        ];
        "3018tu" = mkSystem [
          ./configs/hardware/3018tu_hardware.nix
          ./configs/hardware/laptop.nix
          ./configs/hardware/3018tu.nix
        ];

        common = mkSystem [
          ./configs/hardware/common_hardware.nix
        ];
      };
    };
  }
