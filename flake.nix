{
  description = "NixOS niri config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Noctalia shell + Home Manager module. The package itself comes from
    # nixpkgs (noctalia) in home.nix, so it reuses the same nixpkgs input
    # instead of downloading a second copy.
    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Wayland file manager. Its Home Manager module is wired up in home.nix.
    # The `cachix` branch pins the newest commit that CI has already pushed to
    # https://noctalia.cachix.org. Do NOT add `inputs.nixpkgs.follows` here:
    # overriding any input changes the derivation hash, so every update would
    # be compiled from source instead of downloaded from the binary cache.
    luciole.url = "github:noctalia-dev/luciole/cachix";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      hostname = "nixos";
      username = "gary";

      # Repo location used by programs.nh and shell rebuild aliases.
      flakeDir = "/home/${username}/nixos";
    in
    {
      nixosConfigurations.${hostname} = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit hostname username flakeDir;
        };

        modules = [
          ./configuration.nix

          home-manager.nixosModules.home-manager

          {
            # Home Manager integrated as a NixOS module.
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";

              extraSpecialArgs = {
                inherit inputs flakeDir;
              };

              users.${username} = ./home.nix;
            };
          }
        ];
      };
    };
}
