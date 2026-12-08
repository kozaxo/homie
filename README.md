# homie

My Home Manager setup for Ubuntu, macOS and NixOS.

```
flake.nix         users, systems, outputs
nixos.nix         NixOS module
checks.nix        tests (nix flake check)
home/default.nix  shell, git, tmux, lazygit, tools, fonts
home/desktop/     homie.desktop = "gnome" | null
```

## Ubuntu / macOS

```sh
nix run home-manager -- switch -b backup --flake .#tkoza@aarch64-linux  # first time
home-manager switch --flake .#tkoza@aarch64-linux                       # after that
```

Configs are named `<user>@<system>` for every entry in `users` × `systems` in `flake.nix`.

## NixOS

```nix
inputs.homie.url = "github:kozaxo/homie";
inputs.homie.inputs.nixpkgs.follows = "nixpkgs";

# nixosSystem modules:
inputs.homie.nixosModules.default
{ homie.user = "tkoza"; }
```

This module imports Home Manager itself, so don't import it again. `homie.desktop` is set
to `"gnome"` automatically if GNOME is enabled on the host.

## Notes

- Machine-specific shell setup (ROS, nvm, …) goes in `~/.zshrc.local`, which is untracked.
- On Ubuntu and macOS, install WezTerm, VS Code and Brave with apt or Homebrew.
- Ubuntu 22.04: install the GNOME extensions with Extension Manager (GNOME 42 is too
  old for the ones in nixpkgs). Nix still applies their settings.
- New desktop: add `home/desktop/<name>.nix`, import it and add `<name>` to the list of
  allowed values in `home/desktop/default.nix`.
- Test: `nix flake check`. CI (`.github/workflows/check.yml`) runs it on x86_64 and
  aarch64 Linux and builds the macOS config on every push and pull request.
- Update: `nix flake update`, then switch.
