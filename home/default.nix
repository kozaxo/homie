{ pkgs, lib, ... }:
# Shared Home Manager module: Ubuntu, macOS, NixOS.
{
  imports = [ ./desktop ];

  home.packages = with pkgs; [
    # cli
    bat
    btop
    cloc
    curl
    fastfetch
    fzf
    htop
    jq
    ripgrep
    rsync
    wget
    # dev
    clang-tools
    glab
    lazygit
    pre-commit
    python3Packages.nbdime # git jupyter diff/merge drivers below
    shfmt
    tmuxinator
    tmuxp
    uv
    # security
    gnupg
    keychain
    # fonts
    fira-code
    nerd-fonts.fira-code
  ];

  fonts.fontconfig.enable = true;

  home.sessionPath = [ "$HOME/.local/bin" "$HOME/bin" ];
  home.sessionVariables.EDITOR = "code --wait";

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    oh-my-zsh = {
      enable = true;
      theme = "cloud";
      plugins = [
        "git" "aliases" "alias-finder" "history"
        "copybuffer" "copypath" "copyfile"
        "extract" "universalarchive"
        "keychain" "gpg-agent"
      ];
    };
    shellAliases = {
      cpv = "rsync -ah --info=progress2";
      rsync = "rsync -av --info=progress2";
      src = "source ~/.zshrc";
      mux = "tmuxinator";
    } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      tcn = "mv --force -t ~/.local/share/Trash/files";
    };
    initContent = lib.mkMerge [
      # keychain zstyle must exist before oh-my-zsh loads (omz is at order 800).
      (lib.mkOrder 550 ''
        zstyle :omz:plugins:keychain agents gpg,ssh
      '')
      ''
        function cl() {
          local DIR="''${*:-$HOME}"
          builtin cd "$DIR" && ls -F --color=auto
        }

        # lazygit that cd's to the repo you were in on exit
        function lg() {
          export LAZYGIT_NEW_DIR_FILE=~/.lazygit/newdir
          lazygit "$@"
          if [ -f $LAZYGIT_NEW_DIR_FILE ]; then
            cd "$(cat $LAZYGIT_NEW_DIR_FILE)"
            rm -f $LAZYGIT_NEW_DIR_FILE > /dev/null
          fi
        }

        # Machine-specific bits (ROS, nvm, juliaup, work tools) live outside the flake.
        [[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
      ''
    ];
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.git = {
    enable = true;
    lfs.enable = true;
    ignores = [ "**/.claude/settings.local.json" ];
    settings = {
      user.name = "Tanner Koza";
      user.email = "kozatanner@gmail.com";
      init.defaultBranch = "main";
      merge.conflictstyle = "diff3";
      diff.colorMoved = "default";
      diff.jupyternotebook.command = "git-nbdiffdriver diff";
      merge.jupyternotebook = {
        driver = "git-nbmergedriver merge %O %A %B %L %P";
        name = "jupyter notebook merge driver";
      };
      difftool.nbdime.cmd = ''git-nbdifftool diff "$LOCAL" "$REMOTE" "$BASE"'';
      difftool.prompt = false;
      mergetool.nbdime.cmd = ''git-nbmergetool merge "$BASE" "$LOCAL" "$REMOTE" "$MERGED"'';
      mergetool.prompt = false;
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options.navigate = true;
  };

  programs.lazygit = {
    enable = true;
    settings.git.paging = {
      colorArg = "always";
      pager = "delta --dark --paging=never";
    };
  };

  programs.tmux = {
    enable = true;
    prefix = "C-a";
    extraConfig = ''
      set -g status-left-length 20
      set -g pane-border-format "#{pane_index} #{pane_title}"
      set -g pane-border-status bottom
    '';
  };

  # WezTerm binary comes from apt (Ubuntu), Homebrew (macOS) or nixos.nix.
  xdg.configFile."wezterm/wezterm.lua".source = ./wezterm.lua;
}
