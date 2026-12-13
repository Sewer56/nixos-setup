{pkgs, ...}: {
  # User-specific packages
  home.packages = with pkgs; [
    # System utilities
    file-roller
    brightnessctl
    libsecret # Provides secret-tool for testing keyring
    _010editor
    zip
    unzip
    qpwgraph
    ffmpeg
    bubblewrap

    # Browser (user-specific)
    vivaldi
    vivaldi-ffmpeg-codecs

    # Development tools
    telegram-desktop
    slack
    imhex
    ghidra
    postman
    cmake
    clang-tools # wrapped clangd. resolves nix stdlib out the box

    # Media/torrents
    qbittorrent
    tauon

    # Wine
    wineWow64Packages.stagingFull
    winetricks

    # Gaming/Emulators
    dolphin-emu
    pcsx2
    xenia-canary
    parsec-bin
    r2modman

    # General Tools
    qalculate-gtk
    qdirstat
    feh
    libjxl

    # VPN
    proton-vpn

    # Desktop environment
    waybar
    hyprsunset

    # Development Environment
    devenv
    spec-kit
    pnpm

    # Use JetBrains' patched release until nixpkgs moves past 2026.2.4.
    (rider.overrideAttrs (old:
      lib.optionalAttrs (old.version == "2026.2.4") rec {
        version = "2026.3.1";
        src = fetchurl {
          url = "https://download.jetbrains.com/rider/JetBrains.Rider-${version}.tar.gz";
          sha256 = "2109cb6526e951fafd581f94ca5a1409f58623d52160fac77b3b86a19d8731f2";
        };
        passthru = old.passthru // {buildNumber = "263.8311.205";};
        meta = old.meta // {knownVulnerabilities = [];};

        # The Android debugger uses liblog on the device.
        # Native Microsoft sign-in needs WebKitGTK 4.0, which nixpkgs removed.
        buildInputs = old.buildInputs ++ [curl libsecret];
        autoPatchelfIgnoreMissingDeps = [
          "liblog.so"
          "libwebkit2gtk-4.0.so.37"
          "libjavascriptcoregtk-4.0.so.18"
          "libsoup-2.4.so.1"
        ];
      }))

    # Profiling tools
    hotspot
    heaptrack
    rustc-demangle

    # Worktree manager
    wt

    # File transfer
    filezilla
  ];
}
