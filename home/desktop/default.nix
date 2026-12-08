{ lib, ... }:
# To add a desktop: create ./<name>.nix guarded by `homie.desktop == "<name>"`,
# import it below, and add "<name>" to the enum.
{
  imports = [ ./gnome.nix ];

  options.homie.desktop = lib.mkOption {
    type = lib.types.nullOr (lib.types.enum [ "gnome" ]);
    default = null;
    description = "Desktop environment to configure, or null for none.";
  };
}
