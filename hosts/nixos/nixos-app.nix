# Written by the NixOS app (Dotfiles: shared/nixos). One line per setting you changed there.
# A single value here wins over your other files (lib.mkOverride 90), unless they use lib.mkForce;
# lists and attribute sets are added to yours. Edit or delete lines freely: the app reads them back.
{ lib, pkgs, ... }:
{
  nix.gc.automatic = lib.mkOverride 90 (true);
  services.locate.enable = lib.mkOverride 90 (true);
  services.fwupd.enable = lib.mkOverride 90 (true);
  boot.loader.systemd-boot.configurationLimit = lib.mkOverride 90 (10);
  programs.appimage.binfmt = lib.mkOverride 90 (true);
  programs.appimage.enable = lib.mkOverride 90 (true);
}
