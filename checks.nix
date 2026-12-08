{ self, nixpkgs, system }:
# Run with: nix flake check
let
  lib = nixpkgs.lib;
  pkgs = nixpkgs.legacyPackages.${system};

  # An eval-time condition as a check: fails `nix flake check` with `name` when false.
  ok = name: cond: assert lib.assertMsg cond "check failed: ${name}"; pkgs.runCommand name { } "touch $out";

  hasGnomeExtensions = cfg: lib.any (p: lib.hasPrefix "gnome-shell-extension" (p.name or ""))
    cfg.home.packages;

  # Minimal NixOS host that imports the module the way a real host would.
  nixosHost = gnome: (lib.nixosSystem {
    inherit system;
    modules = [
      self.nixosModules.default
      {
        homie.user = "tkoza";
        users.users.tkoza.isNormalUser = true;
        services.desktopManager.gnome.enable = gnome;
        fileSystems."/" = { device = "/dev/null"; fsType = "ext4"; };
        boot.loader.grub.enable = false;
        system.stateVersion = "25.11";
      }
    ];
  }).config;
  gnomeHost = nixosHost true;
  plainHost = nixosHost false;

  ubuntu = self.homeConfigurations."tkoza@${system}";
  mac = self.homeConfigurations."tkoza@aarch64-darwin".config;
in
{
  # Every user@system config evaluates, including macOS ones we can't build here.
  homes-evaluate = ok "homes-evaluate"
    (lib.all (c: c.activationPackage.drvPath != "") (lib.attrValues self.homeConfigurations));

  # Builds this system's Ubuntu config and inspects the files it would install.
  ubuntu-home = pkgs.runCommand "ubuntu-home" { nativeBuildInputs = [ pkgs.zsh ]; } ''
    gen=${ubuntu.activationPackage}
    f=$gen/home-files
    zsh -n $f/.zshrc
    # keychain zstyle only works if set before oh-my-zsh is sourced
    zstyle=$(grep -n 'keychain agents' $f/.zshrc | cut -d: -f1)
    omz=$(grep -n 'oh-my-zsh.sh' $f/.zshrc | cut -d: -f1)
    [ "$zstyle" -lt "$omz" ]
    grep -q 'zshrc.local' $f/.zshrc
    grep -q 'delta' $f/.config/git/config
    grep -q 'git-nbdiffdriver' $f/.config/git/config
    grep -q 'prefix C-a' $f/.config/tmux/tmux.conf
    test -f $f/.config/wezterm/wezterm.lua
    test -f $f/.config/lazygit/config.yml
    test -d $gen/home-path/share/themes/kanagawa-dark-Dark
    test -d $gen/home-path/share/icons/Kanagawa
    touch $out
  '';

  ubuntu-gnome = ok "ubuntu-gnome" (ubuntu.config.homie.desktop == "gnome");
  # Ubuntu 22.04's GNOME 42 can't load nixpkgs' extensions, so Nix must not install them.
  ubuntu-no-extensions = ok "ubuntu-no-extensions" (!hasGnomeExtensions ubuntu.config);

  mac-no-desktop = ok "mac-no-desktop" (mac.homie.desktop == null && mac.dconf.settings == { });

  nixos-gnome = ok "nixos-gnome" (
    gnomeHost.home-manager.users.tkoza.homie.desktop == "gnome"
    && hasGnomeExtensions gnomeHost.home-manager.users.tkoza
    && gnomeHost.users.users.tkoza.shell == pkgs.zsh
    && gnomeHost.system.build.toplevel.drvPath != ""
  );

  nixos-no-desktop = ok "nixos-no-desktop" (
    plainHost.home-manager.users.tkoza.homie.desktop == null
    && plainHost.system.build.toplevel.drvPath != ""
  );
}
