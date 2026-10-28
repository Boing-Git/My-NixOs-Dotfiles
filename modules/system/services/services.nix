{ config, pkgs, lib, ... }:

{
    services.gvfs.enable = true;
    services.usbmuxd.enable = true;
    security.polkit.enable = true;
    programs.coolercontrol.enable = true;

  services.keyd = {
    enable = true;
    keyboards = {
      default = {
        ids = [ "*" ];
        settings = {
          main = {
            alt = "overload(control, oneshot(alt_double_tap))";
            control = "alt";  # not layer(alt) — see below
            leftcontrol = "leftalt";
          };

          alt_double_tap = {
            alt = "oneshot(meta)";
          };
        };
      };
    };
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
      pulse.enable = true;
    };

    services.auto-cpufreq.enable = true;
    services.udev.extraRules = ''
     KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="e117", ATTRS{idProduct}=="6162", MODE="0660", TAG+="uaccess"
   '';
}
