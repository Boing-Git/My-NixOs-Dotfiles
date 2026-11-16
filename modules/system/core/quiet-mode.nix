{ config, pkgs, lib, ... }:

let
  smi = "${config.hardware.nvidia.package.bin}/bin/nvidia-smi";

  setCpu = governor: epp: maxFreq: ''
    for c in /sys/devices/system/cpu/cpu[0-9]*/cpufreq; do
      echo ${governor} > $c/scaling_governor
      echo ${epp} > $c/energy_performance_preference
      echo ${maxFreq} > $c/scaling_max_freq
    done
  '';

  quietOn = pkgs.writeShellScript "quiet-mode-on" ''
    ${setCpu "powersave" "power" "2800000"}
    ${smi} -pl 150
    ${smi} -lgc 210,1200
  '';

  # Restores the normal profile: gaming.nix's performance governor and graphics.nix's GPU cap.
  quietOff = pkgs.writeShellScript "quiet-mode-off" ''
    ${setCpu "performance" "performance" "$(cat /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq)"}
    ${smi} -pl 280
    ${smi} -lgc 210,1755
  '';

  quiet-mode = pkgs.writeShellScriptBin "quiet-mode" ''
    case "''${1:-toggle}" in
      on) systemctl start quiet-mode ;;
      off) systemctl stop quiet-mode ;;
      status) systemctl is-active --quiet quiet-mode && echo on || echo off ;;
      toggle) if systemctl is-active --quiet quiet-mode; then systemctl stop quiet-mode; else systemctl start quiet-mode; fi ;;
      *) echo "usage: quiet-mode [on|off|toggle|status]"; exit 1 ;;
    esac
  '';
in
{
  systemd.services.quiet-mode = {
    description = "Quiet mode: lower CPU and GPU power to reduce fan noise";
    after = [ "nvidia-power-cap.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = quietOn;
      ExecStop = quietOff;
    };
  };

  environment.systemPackages = [ quiet-mode ];

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          action.lookup("unit") == "quiet-mode.service" &&
          subject.user == "boing") {
        return polkit.Result.YES;
      }
    });
  '';
}
