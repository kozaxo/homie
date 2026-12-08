{ config, lib, pkgs, ... }:
# GNOME look and keybindings, taken from `dconf dump` on the Ubuntu VM.
let
  kanagawa-src = pkgs.fetchFromGitHub {
    owner = "Fausto-Korpsvart";
    repo = "Kanagawa-GKT-Theme";
    rev = "55ca4ba249eba21f861b9866b71ab41bb8930318";
    hash = "sha256-UdMoMx2DoovcxSp/zBZ3PRv/Qpj+prd0uPm1gmdak2E=";
  };
  kanagawa-theme = pkgs.stdenvNoCC.mkDerivation {
    pname = "kanagawa-gtk-theme";
    version = "unstable-2025-10-23";
    src = kanagawa-src;
    nativeBuildInputs = [ pkgs.sassc ];
    installPhase = ''
      patchShebangs themes
      mkdir -p $out/share/themes $out/share/icons
      bash themes/install.sh -d $out/share/themes -n kanagawa-dark -c dark
      cp -r icons/Kanagawa $out/share/icons/
    '';
  };
  noBinds = names: lib.genAttrs names (_: lib.hm.gvariant.mkEmptyArray lib.hm.gvariant.type.string);
  extensions = with pkgs.gnomeExtensions; [ dash-to-dock arcmenu user-themes vitals paperwm ];
in
{
  config = lib.mkIf (config.homie.desktop == "gnome") {
    home.packages = [ kanagawa-theme pkgs.yaru-theme ]
      # shortcut: Ubuntu 22.04 ships GNOME 42, too old for nixpkgs' extensions, so there they
      # stay installed via extension-manager; on NixOS Nix provides them.
      ++ lib.optionals (!config.targets.genericLinux.enable) extensions;

    dconf.settings = {
      "org/gnome/desktop/interface" = {
        clock-show-seconds = true;
        clock-show-weekday = false;
        color-scheme = "prefer-dark";
        cursor-theme = "Yaru";
        font-hinting = "slight";
        gtk-theme = "kanagawa-dark-Dark";
        icon-theme = "Kanagawa";
      };
      "org/gnome/desktop/input-sources".xkb-options = [ "compose:caps" ];

      # PaperWM does the tiling, so GNOME's own window/workspace bindings are cleared.
      "org/gnome/desktop/wm/keybindings" = noBinds [
        "maximize" "minimize" "unmaximize"
        "move-to-monitor-down" "move-to-monitor-left" "move-to-monitor-right" "move-to-monitor-up"
        "switch-applications" "switch-applications-backward" "switch-group" "switch-group-backward"
        "switch-to-workspace-1" "switch-to-workspace-last" "switch-to-workspace-left" "switch-to-workspace-right"
      ];
      "org/gnome/shell/keybindings" = noBinds [ "focus-active-notification" "shift-overview-down" "shift-overview-up" ];
      "org/gnome/mutter" = {
        attach-modal-dialogs = false;
        edge-tiling = false;
        overlay-key = "Super_L";
        workspaces-only-on-primary = false;
      };
      "org/gnome/mutter/keybindings" = {
        toggle-tiled-left = [ "<Super>Left" ];
        toggle-tiled-right = [ "<Super>Right" ];
      };
      "org/gnome/mutter/wayland/keybindings" = noBinds [ "restore-shortcuts" ];

      "org/gnome/settings-daemon/plugins/media-keys" = noBinds [ "rotate-video-lock-static" "screensaver" "terminal" ] // {
        custom-keybindings = [ "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/" ];
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
        binding = "<Primary><Alt>t";
        command = "wezterm";
        name = "WezTerm";
      };

      "org/gnome/shell" = {
        disable-user-extensions = false;
        disabled-extensions = [ "ding@rastersoft.com" "ubuntu-dock@ubuntu.com" ];
        enabled-extensions = [
          "dash-to-dock@micxgx.gmail.com"
          "arcmenu@arcmenu.com"
          "user-theme@gnome-shell-extensions.gcampax.github.com"
          "Vitals@CoreCoding.com"
          "paperwm@paperwm.github.com"
        ];
        favorite-apps = [ "org.gnome.Nautilus.desktop" "code.desktop" "brave-browser.desktop" ];
      };
      "org/gnome/shell/extensions/user-theme".name = "kanagawa-dark-Dark";
      "org/gnome/shell/extensions/dash-to-dock" = {
        background-opacity = 0.8;
        dash-max-icon-size = 48;
        dock-position = "RIGHT";
        height-fraction = 0.9;
        preferred-monitor = -2;
      };
      "org/gnome/shell/extensions/arcmenu" = {
        enable-menu-hotkey = true;
        menu-background-color = "rgb(15,1,37)";
        menu-border-color = "rgb(63,62,64)";
        menu-button-appearance = "Icon";
        menu-foreground-color = "rgb(211,218,227)";
        menu-item-active-bg-color = "rgba(228,228,226,0.15)";
        menu-item-active-fg-color = "rgb(255,255,255)";
        menu-item-hover-bg-color = "rgba(238,238,236,0.08)";
        menu-item-hover-fg-color = "rgb(255,255,255)";
        menu-layout = "Runner";
        menu-position-alignment = 50;
        menu-separator-color = "rgb(63,62,64)";
        override-menu-theme = true;
        position-in-panel = "Left";
        search-entry-border-radius = lib.hm.gvariant.mkTuple [ true 25 ];
        show-activities-button = false;
      };
      "org/gnome/shell/extensions/vitals" = {
        alphabetize = false;
        fixed-widths = true;
        hide-icons = false;
        hot-sensors = [ "_memory_usage_" "__network-rx_max__" "_processor_usage_" "_storage_free_" ];
        show-battery = false;
        show-storage = true;
        storage-measurement = 0;
        storage-path = "/";
        use-higher-precision = false;
      };
      "org/gnome/shell/extensions/paperwm" = {
        horizontal-margin = 30;
        vertical-margin = 30;
        vertical-margin-bottom = 30;
        window-gap = 30;
        show-window-position-bar = false;
        use-default-background = true;
      };
      "org/gnome/shell/extensions/paperwm/keybindings" = {
        move-down = [ "<Control><Super>Down" ];
        move-down-workspace = [ "<Control><Super>Page_Down" "<Shift><Super>j" ];
        move-left = [ "<Control><Super>comma" "<Shift><Super>comma" "<Control><Super>Left" "<Shift><Super>h" ];
        move-right = [ "<Control><Super>period" "<Shift><Super>period" "<Control><Super>Right" "<Shift><Super>l" ];
        move-up = [ "<Control><Super>Up" ];
        move-up-workspace = [ "<Control><Super>Page_Up" "<Shift><Super>k" ];
        switch-down-workspace = [ "<Super>j" ];
        switch-left = [ "<Super>h" ];
        switch-right = [ "<Super>l" ];
        switch-up-workspace = [ "<Super>k" ];
      };
    };
  };
}
