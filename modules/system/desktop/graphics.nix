{ config, pkgs, lib, inputs, ... }:

{
  services.xserver.enable = true;

  services.displayManager.sddm = {
    enable = true;
    theme = "pixie";
    wayland.enable = true;
    wayland.compositor = "kwin";

    # Crucial for Qt6: Use the KDE/Qt6 build of SDDM to fix missing
    # cursors and module errors.
    package = pkgs.kdePackages.sddm;

    # Make cursor visible on the SDDM login screen
    settings = {
      Theme = {
        CursorTheme = "GoogleDot-Black";
        CursorSize = 24;
      };
      # Pass cursor env vars to the greeter so the theme is picked up
      General = {
        InputMethod = "";
      };
    };

    # Required dependencies for Qt6 themes
    extraPackages = [
      pkgs.kdePackages.qtsvg
      pkgs.kdePackages.qtdeclarative
      pkgs.kdePackages.qt5compat
    ];
  };

  services.displayManager.defaultSession = "hyprland";

  # Ensure SDDM's greeter process can find the cursor theme
  systemd.services.display-manager.environment = {
    XCURSOR_THEME = "GoogleDot-Black";
    XCURSOR_SIZE = "24";
    XCURSOR_PATH = "/run/current-system/sw/share/icons";
  };

  # Pixie SDDM theme package + cursor for the login screen
  environment.systemPackages = [
    inputs.pixie-sddm.packages.${pkgs.stdenv.hostPlatform.system}.pixie-sddm
    pkgs.google-cursor
    pkgs.ddcutil
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.i2c.enable = true;

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    open = false;
    nvidiaSettings = true;
    # A/B test: was `.latest` (615.71.09) — pinned to `.production` (595.104.02) to rule out
    # a driver-branch bug after quickshell crashes kept recurring on .latest at both 8-bit and 10-bit.
    package = config.boot.kernelPackages.nvidiaPackages.production;
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  # Mitigation for Xid 79 ("GPU has fallen off the bus"): cap power and boost clock
  # to cut the 3080 Ti's transient power spikes. Remove this unit to revert.
  hardware.nvidia.nvidiaPersistenced = true;
  systemd.services.nvidia-power-cap = {
    description = "Cap NVIDIA GPU power limit and graphics clocks";
    wantedBy = [ "multi-user.target" ];
    after = [ "nvidia-persistenced.service" ];
    requires = [ "nvidia-persistenced.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = [
        "${config.hardware.nvidia.package.bin}/bin/nvidia-smi -pl 280"
        "${config.hardware.nvidia.package.bin}/bin/nvidia-smi -lgc 210,1755"
      ];
      ExecStop = [
        "${config.hardware.nvidia.package.bin}/bin/nvidia-smi -pl 350"
        "${config.hardware.nvidia.package.bin}/bin/nvidia-smi -rgc"
      ];
    };
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };
}
