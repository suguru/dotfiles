{ config, pkgs, lib, ... }:

{
  home = {
    username = "suguru.namura";
    homeDirectory = "/Users/suguru.namura";
    stateVersion = "26.05"; # Please read the comment before changing.

    packages = with pkgs; [
      git
      fzf
      jq
      uv
      ripgrep
      go
      nodejs_26
      pnpm
      gh
      nh
      pngquant
      helix
      lazygit
      lazydocker
      worktrunk
      mise
      colima
      devenv
      zed-editor
    ];

    file = {
      # # Building this configuration will create a copy of 'dotfiles/screenrc' in
      # # the Nix store. Activating the configuration will then make '~/.screenrc' a
      # # symlink to the Nix store copy.
      # ".screenrc".source = dotfiles/screenrc;

      # # You can also set the file content immediately.
      # ".gradle/gradle.properties".text = ''
      #   org.gradle.console=verbose
      #   org.gradle.daemon.idletimeout=3600000
      # '';
    };

    sessionVariables = {
      # EDITOR = "emacs";
    };
    sessionPath = [
      "$HOME/.local/bin"
      "$HOME/.cargo/bin"
      "$HOME/.bun/bin"
      "$HOME/go/bin"
    ];
  };

  programs = {
    home-manager = {
      enable = true;
    };
    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      historySubstringSearch.enable = true;
      syntaxHighlighting.enable= true;
      sessionVariables = {
        GLAMOUR_STYLE = "dark";
      };
      shellAliases = {
        g = "git";
        gs = "git status";
        gp = "git pull";
        gc = "git commit";
        gw = "git worktree";
        ll = "ls -al";
        ".." = "cd ..";
        "--" = "cd --";
      };
    };
    starship = {
      enable = true;
      settings = {
        add_newline = true;
        command_timeout = 1300;
        scan_timeout = 50;
        format = "$all$nix_shell$nodejs$lua$golang$rust$php$git_branch$git_commit$git_state$git_status\n$username$hostname$directory";
        character = {
          success_symbol = "[](bold green) ";
          error_symbol = "[✗](bold red) ";
        };
      };
    };
    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };
    devenv = {
      enable = true;
      enableZshIntegration = true;
    };
    lazygit = {
      enable = true;
      settings = {
        git.overrideGpg = true;
        os.editPreset = "vscode";
      };
    };
    mise = {
      enable = true;
      enableZshIntegration = true;
    };
    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
      vimdiffAlias = true;
      sideloadInitLua = true;
      initLua = builtins.readFile ./lazyvim.lua;
      extraPackages = [
        pkgs.fd
        pkgs.tree-sitter
      ];
    };
    nh = {
      enable = true;
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep-since 14d --keep-one";
      };
    };
  };
}
