{ config, pkgs, lib, inputs, ... }:
let
  hyprglass = pkgs.callPackage ./hyp333rglass.nix { };
  claude-desktop = pkgs.callPackage ./claude-desktop.nix { };
in
{
  home.username = "boing";
  home.homeDirectory = "/home/boing";
  home.stateVersion = "26.05";

  home.extraBuilderCommands = ''
    rm -rf $out/share/icons/Papirus-Light
  '';

  imports = [
    inputs.zen-browser.homeModules.beta
    inputs.spicetify-nix.homeManagerModules.default
    inputs.omniformis.homeManagerModules.default
    ./ui/gtk.nix
    ./programs/vscodium.nix
    ./programs/zed.nix
    ./programs/git.nix
    ./programs/spicetify.nix
    ./programs/neovim.nix
    ./programs/omniformis.nix
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    extraConfig = " "; # Needs to be non-empty string to bypass the home-manager check
  };

  xdg.desktopEntries.antigravity-scaled = {
    name = "Google Antigravity (Scaled)";
    exec = "antigravity-ide --force-device-scale-factor=2 %U";
    icon = "antigravity-ide";
    categories = [
      "Development"
      "IDE"
    ];
  };

  xdg.desktopEntries.spotify = {
    name = "Spotify";
    exec = "/home/boing/.local/bin/spotify %U";
    icon = "spotify-client";
    categories = [ "Audio" "Music" ];
  };

  xdg.desktopEntries.steam = {
    name = "Steam";
    exec = "steam %U";
    icon = "steam";
    categories = [ "Network" "FileTransfer" "Game" ];
    terminal = false;
    type = "Application";
  };

  xdg.configFile = {
    "xdg-terminals.list".text = "foot.desktop\n";
    "hypr/.luarc.json".enable = false;
    "hypr/hyprland.lua".enable = false;
  };

  home.activation.clearStaleBackups = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    $DRY_RUN_CMD rm -f $HOME/.config/gtk-3.0/gtk.css.hm-backup
    $DRY_RUN_CMD rm -f $HOME/.config/gtk-4.0/gtk.css.hm-backup
  '';

  home.pointerCursor = {
    enable = true;
    name = "GoogleDot-Black";
    package = pkgs.google-cursor;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  home.packages = with pkgs; [
    claude-code
    claude-desktop
    fastfetch
    pavucontrol
    vscodium
    spotify
    spicetify-cli
    google-cursor
    dejavu_fonts
    prismlauncher
    hyprpicker
    pipes
    inotify-tools
    ncdu
    gsettings-desktop-schemas
    hyprglass
  ];

  home.sessionVariables = {
    EDITOR = "codium";
    # from the packages, so it follows their updates: fixed store paths went stale (Quickshell
    # 0.3.0 / Qt 6.11 under a Qt 6.12 Quickshell) and broke QtQuick.Controls in the old shell
    QML_IMPORT_PATH = "${pkgs.quickshell}/lib/qt-6/qml:${pkgs.kdePackages.qtdeclarative}/lib/qt-6/qml";
  };

  xresources.properties = {
    "Xft.antialias" = 1;
    "Xft.hinting" = 1;
    "Xft.hintstyle" = "hintslight";
    "Xft.rgba" = "none";
    "Xft.lcdfilter" = "lcdnone";
  };

  programs.home-manager.enable = true;
  programs.zen-browser.enable = true;
  programs.starship = {
    enable = true;
    enableFishIntegration = false;
  };
  
  programs.direnv = {
    enable = true;
    enableBashIntegration = true; # see note on other shells below
    nix-direnv.enable = true;
    config.global.hide_env_diff = true; # no wall of +VAR names on cd
  };

  programs.bash.enable = true;
}
