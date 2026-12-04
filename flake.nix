{
  description = "NixOS + home-manager config for the ThinkPad T15";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Prebuilt "which package has this file" index, refreshed weekly upstream.
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, sops-nix, nix-index-database, ... }: {
    nixosConfigurations.t15 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./nixos/configuration.nix
        sops-nix.nixosModules.sops
        nix-index-database.nixosModules.nix-index
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # If a file home-manager wants to manage already exists, move it aside instead of failing.
          home-manager.backupFileExtension = "hm-bak";
          home-manager.users.jesus = import ./home;
        }
      ];
    };
  };
}
