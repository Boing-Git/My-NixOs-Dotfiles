{ config, pkgs, lib, ... }:

{
  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_US.UTF-8";
  system.stateVersion = "26.05";
  
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.settings = {
    cores = 0;
    max-jobs = "auto";
    http-connections = 50;
    auto-optimise-store = true;

    # NixOS's CUDA cache: ollama-cuda (the assistant's local AI) comes ready-built from it
    # instead of compiling CUDA for hours
    extra-substituters = [ "https://cache.nixos-cuda.org" ];
    extra-trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
  };

  nixpkgs.config.allowUnfree = true;

  environment.sessionVariables = {
    NIXOS_OZONE_HLM = "1";
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_HWP = "1";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    LIBVA_DRIVER_NAME = "nvidia";
    PROTON_ENABLE_NVAPI = "1";
    DXVK_NVAPI_ALLOW_OTHER_PROG = "1";
    VKD3D_CONFIG = "no_upload_hvv,no_dxr";
  };
  
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0b05", ATTR{idProduct}=="1910", ATTR{power/control}="on"
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="1a86", ATTR{idProduct}=="8095", ATTR{power/control}="on"
  '';


  services.desktopManager.gnome.enable = true;
  services.power-profiles-daemon.enable = false;

  # To disable installing GNOME's suite of applications
  # and only be left with GNOME shell.
  services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;
}
