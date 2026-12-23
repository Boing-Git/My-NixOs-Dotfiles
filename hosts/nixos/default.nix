{ config, pkgs, lib, ... }:

{
  imports = [
    ./nixos-app.nix   # the NixOS app's settings
    ./hardware-configuration.nix
    ../../modules/system/core/boot.nix
    ../../modules/system/core/networking.nix
    ../../modules/system/core/users.nix
    ../../modules/system/core/environment.nix
    ../../modules/system/core/security.nix
    ../../modules/system/core/quiet-mode.nix
    ../../modules/system/desktop/fonts.nix
    ../../modules/system/desktop/graphics.nix
    ../../modules/system/services/services.nix
    ../../modules/system/services/surinder-setup.nix
    ../../modules/system/services/virt-management.nix
    ../../modules/system/services/sunshine.nix
    ../../modules/system/programs/packages.nix
    ../../modules/system/programs/default.nix
    ../../modules/system/programs/maccel.nix
    ../../modules/system/programs/gaming.nix
  ];

  services.surinder-setup.enable = lib.mkForce false;
  programs.virt-management.enable = true;
  services.custom-sunshine.enable = false;

}
