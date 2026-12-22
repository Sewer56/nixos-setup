{
  pkgs,
  config,
  inputs,
  ...
}: {
  imports = [
    ./packages.nix
    ./desktop/hyprland.nix
    ./desktop/desktop-entries.nix
    ./shell.nix
    ./programs/terminal.nix
    ./programs/git-ai.nix
    ./programs/starship.nix
    ./programs/monitor.nix
    ./programs/fetch.nix
    ./programs/email.nix
    ./programs/video-player.nix
    ./programs/vesktop.nix
    ./programs/udiskie.nix
    ./programs/file-manager.nix
    ./programs/mangohud.nix
    ./programs/rust.nix
    ./programs/go.nix
    ./programs/ruby.nix
    ./programs/direnv.nix
    ./programs/opencode-auto-poweroff.nix
    ./programs/basalt.nix
    ./programs/music-streaming.nix
    inputs.opencode-config.homeManagerModules.default
    # age.secrets declarations live in the private nixos-secrets repo.
    inputs.nixos-secrets.homeManagerModules.default
    ./programs/corsair/ckb-next.nix
    ./programs/password-manager.nix
    ./programs/gnome-keyring.nix
    ./programs/uv.nix
    ./themes/default.nix
    ./theme.nix
  ];

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "sewer";
  home.homeDirectory = "/home/sewer";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # Enable font configuration (system-level now handles fonts)
  fonts.fontconfig.enable = true;

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.05"; # Please read the comment before changing.

  # Ensure systemd user services start automatically during Home Manager activation
  # This is required for services that depend on agenix secrets
  systemd.user.startServices = "sd-switch";

  # User-specific packages
  home.packages = with pkgs; [
    # Development tools
    vscode
    gitkraken

    # Note taking
    obsidian

    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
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

  # Git configuration
  programs.git = {
    enable = true;
    signing = {
      format = "ssh";
      key = "${config.home.homeDirectory}/.ssh/id_signing";
      signByDefault = true;
    };
    settings = {
      user = {
        name = "Sewer56";
        email = "sewer@sewer56.dev";
      };
    };
    lfs.enable = true;
    package = pkgs.gitFull;
  };
  programs.gh.enable = true;
  programs.gh.gitCredentialHelper.enable = true;

  # Configure nix access tokens to avoid GitHub rate limiting
  nix.extraOptions = ''
    !include ${config.age.secrets.nix-access-tokens.path}
  '';

  # Environment variables
  home.sessionVariables = {
    NEXUS_API_KEY = "$(cat ${config.age.secrets.nexus-api-key.path})";
    RELOADED_WIKI_GITHUB_TOKEN_FILE = "${config.age.secrets.reloaded-wiki-search-github-api-key.path}";
    RELOADEDIIMODS = "/home/sewer/Desktop/Reloaded-II/Mods";
  };
}
