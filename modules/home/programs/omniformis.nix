{ config, pkgs, lib, ... }:

{
  programs.omniformis = {
    enable = true;
    # Hyprland reads ~/.config/hypr straight from this checkout instead of a copy frozen at the
    # last Home Manager switch, so hand edits and the Quickshell Settings page's Hyprland
    # options (which write into hypr/modules/variables.lua and keybinds.lua) actually apply on
    # `hyprctl reload`.
    dotfilesDir = "/home/boing/Dotfiles";
    quickshell.enable = true;
    hyprland.enable = true;
    wezterm.enable = true;
    fish.enable = true;
    btop.enable = true;
    cava.enable = true;
    nvim.enable = true;
    nvtop.enable = true;
    fastfetch.enable = true;
    qt5ct.enable = true;
    qt6ct.enable = true;
    nwg-look.enable = true;
    starship.enable = true;
    color-schemes.enable = true;
    matugen.enable = true;
    qtengine.enable = true;
  };
}
