{
  description = "Portable Home Manager config for Ubuntu, macOS and NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }:
    let
      users = [ "tkoza" "kozaxo" ];
      systems = [ "aarch64-linux" "x86_64-linux" "aarch64-darwin" ];

      # Standalone Home Manager for Ubuntu / macOS.
      mkHome = system: user: home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.${system};
        modules = [
          ./home
          ({ pkgs, ... }: {
            home.username = user;
            home.homeDirectory = (if pkgs.stdenv.hostPlatform.isDarwin then "/Users/" else "/home/") + user;
            home.stateVersion = "25.11";
            programs.home-manager.enable = true;
            targets.genericLinux.enable = pkgs.stdenv.hostPlatform.isLinux; # non-NixOS Linux
            homie.desktop = if pkgs.stdenv.hostPlatform.isLinux then "gnome" else null;
          })
        ];
      };
    in
    {
      homeManagerModules.default = ./home;
      nixosModules.default = import ./nixos.nix { inherit home-manager; };

      # One config per user per system, named "<user>@<system>".
      # Apply with: home-manager switch --flake .#tkoza@aarch64-linux
      homeConfigurations = builtins.listToAttrs (nixpkgs.lib.concatMap
        (user: map (system: { name = "${user}@${system}"; value = mkHome system user; }) systems)
        users);

      checks = nixpkgs.lib.genAttrs [ "aarch64-linux" "x86_64-linux" ]
        (system: import ./checks.nix { inherit self nixpkgs system; });
    };
}
