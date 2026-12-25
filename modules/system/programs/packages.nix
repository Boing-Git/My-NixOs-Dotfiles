{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

let
  hyprcorners = pkgs.rustPlatform.buildRustPackage rec {
    pname = "hyprcorners";
    version = "master";

    src = pkgs.fetchFromGitHub {
      owner = "ArnoDarkrose";
      repo = "hyprcorners";
      rev = "master";
      hash = "sha256-Wk5lAMmb+caXo8mZTApOpuQia0zEVuZOrhGdL8rUrpQ=";
    };

    cargoHash = "sha256-zQbd1j77kbE+ZJTx7HfnESLrKOy7JVtRYuUSv8iyT7w=";
  };
in
{

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    quickshell
    hyperhdr
    git
    lazygit
    vscodium
    wezterm
    foot
    xdg-terminal-exec
    nautilus
    nerd-fonts.space-mono
    (papirus-icon-theme.override { color = "brown"; })
    file-roller
    libheif
    libde265
    glycin-loaders
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-libav
    libimobiledevice
    ifuse
    (pkgs.spotify.override {
      deviceScaleFactor = 1.0;
    })
    jq
    btop
    eza
    zoxide
    wl-clipboard
    cliphist
    xdg-utils
    gtk3
    desktop-file-utils
    cairo
    pango
    tree
    gobject-introspection
    cbonsai
    nitch
    lua
    awww
    loupe
    grim
    playerctl
    satty
    blanket
    github-cli
    nixfmt
    nixd
    antigravity-ide
    vlc
    obs-studio
    losslesscut
    # handbrake  # off 2026-12-25: its ffmpeg patch fails in nixpkgs cdaea04; put back once it builds
    wget
    qemu_full
    libvirt
    dnsmasq
    hypridle
    keyd
    openssl
    cava
    vesktop
    kicad

    ddcutil
    brightnessctl
    lm_sensors
    networkmanager
    pipewire
  
    fish
    bash
    app2unit
    swappy
    wl-clipboard
    libqalculate

    aubio
    libcava
    fftw
    xkeyboard-config

    material-symbols
    rubik
    nerd-fonts.caskaydia-cove
    (google-fonts.override { fonts = [ "SpaceMono" ]; })

    inputs.hexecute.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.matugen.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.loaf.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
