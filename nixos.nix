{ home-manager }:
# NixOS module: puts the home config on one user. Do not also import
# home-manager.nixosModules.home-manager in your host; this module does.
{ config, lib, pkgs, ... }:
let cfg = config.homie; in
{
  imports = [ home-manager.nixosModules.home-manager ];

  options.homie.user = lib.mkOption {
    type = lib.types.str;
    description = "Existing user that gets the home configuration.";
  };

  config = {
    programs.zsh.enable = true; # registers zsh in /etc/shells
    users.users.${cfg.user}.shell = pkgs.zsh;
    environment.systemPackages = [ pkgs.wezterm ];

    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.backupFileExtension = "hm-bak";
    home-manager.users.${cfg.user} = {
      imports = [ ./home ];
      home.stateVersion = lib.mkDefault "25.11";
      homie.desktop = lib.mkDefault (if config.services.desktopManager.gnome.enable then "gnome" else null);
    };
  };
}
