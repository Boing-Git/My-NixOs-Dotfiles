{ config, pkgs, lib, inputs, ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [
    "usbcore.autosuspend=-1"
    "nvidia-drm.modeset=1"
    "nvidia-drm.fbdev=1"
    "nvidia.NVreg_PreserveVideoMemoryAllocations=1"
    "nvidia.NVreg_EnableGpuFirmware=0"
    "split_lock_detect=off"
    "pcie_aspm=off"
    "quiet"
    "splash"
  ];
  boot.extraModprobeConfig = ''
    options rtw88_core disable_aspm=y disable_lps_deep=y
    options rtl8821ae aspm=0 swenc=1 ips=0
  '';
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelModules = [ "ntsync" ];
  boot.supportedFilesystems = [ "ntfs" ];
  boot.kernel.sysctl = {
    "net.core.netdev_max_backlog" = 16384;
    "net.core.rmem_default" = 1048576;
    "net.core.rmem_max" = 16777216;
    "net.core.wmem_default" = 1048576;
    "net.core.wmem_max" = 16777216;
    "net.core.optmem_max" = 65536;
    "net.ipv4.tcp_rmem" = "4096 1048576 2097152";
    "net.ipv4.tcp_wmem" = "4096 65536 16777216";
    "net.ipv4.udp_rmem_min" = 16384;
    "net.ipv4.udp_wmem_min" = 16384;
    "net.ipv4.tcp_congestion_control" = "bbr";
    "net.core.default_qdisc" = "fq"; # BBR performs optimal pacing with fq rather than fq_codel
    "net.core.netdev_budget" = 600;
    "net.core.netdev_budget_usecs" = 8000;
  };

  boot.plymouth = {
  enable = true;
  theme = "dial-e";
  themePackages = [
    (pkgs.runCommand "plymouth-dial-e" { } ''
      mkdir -p $out/share/plymouth/themes/dial-e
      cp ${inputs.omniformis}/plymouth/dial-e/{dial-e.plymouth,dial-e.script,frame-*.png} $out/share/plymouth/themes/dial-e/
      substituteInPlace $out/share/plymouth/themes/dial-e/dial-e.plymouth --replace-fail "@out@" "$out"
      '')
    ];
  };
  # a quiet boot, and Plymouth handing over smoothly to SDDM
  boot.consoleLogLevel = 3;

  # Limit tmpfs sizes to free up perceived RAM
  boot.devShmSize = "4G";
  boot.runSize = "4G";
  security.wrapperDirSize = "2G";

  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 16 * 1024;
  }];
}
