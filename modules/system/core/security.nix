{ config, pkgs, lib, ... }:

{
  security.polkit.enable = true;
  security.pam.services.system-auth = {};

  # GNOME keyring is enabled via services.desktopManager.gnome, but NixOS only
  # wires its PAM unlock hook into "gdm" by default. Since SDDM is the display
  # manager here, the hook has to be added to it explicitly or the login
  # keyring never gets unlocked at login.
  security.pam.services.sddm.enableGnomeKeyring = true;
}
