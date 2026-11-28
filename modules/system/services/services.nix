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
     KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="e117", ATTRS{idProduct}=="6162", MODE="0666"
   '';

  # The local AI for the Dotfiles' assistant (Super + A, or pull down from the top edge;
  # ~/Dotfiles/docs/assistant.md): Ollama on the graphics card, listening on 127.0.0.1 only,
  # with a model that can call tools (about 5 GB, downloaded once after the rebuild)
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    loadModels = [ "qwen3:8b" ];
  };
}
