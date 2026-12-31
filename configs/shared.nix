{ inputs, pkgs, ... }: {

  imports = [
    ./system.nix
    ./silentsddm/sddm.nix
    ./packages.nix
    ./keyd.nix
    # inputs.nix-flatpak.nixosModules.nix-flatpak
    inputs.home-manager.nixosModules.home-manager
    inputs.nix-index-database.nixosModules.default
    # inputs.mikuPlymouth.nixosModules.default
    inputs.mangowm.nixosModules.mango
    inputs.umbriel.nixosModules.default
  ];

  nixpkgs.overlays = [
    inputs.mac-style-plymouth.overlays.default
    inputs.ytm-player.overlays.default
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.chriz = import ../home-manager/home.nix;
    backupFileExtension = "backup";
    };

}
