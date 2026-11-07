{ config, pkgs, lib, ... }:

{
  # maccel's flake doesn't pass kernelModuleMakeFlags, so its .ko gets no kmodigest
  # certificate and nixpkgs' kernel modules aggregation fails on kernel >= 7.3.
  system.modulesTree = lib.mkForce (
    [ (lib.getOutput "modules" config.boot.kernelPackages.kernel) ]
    ++ map (
      m:
      if (m.pname or "") == "maccel-dkms" then
        m.overrideAttrs (old: {
          postFixup = ''
            ${lib.getExe pkgs.kmodigest} $out/lib/modules/${config.boot.kernelPackages.kernel.modDirVersion}/kernel/drivers/usb/maccel.ko
          '';
        })
      else
        m
    ) config.boot.extraModulePackages
  );

  hardware.maccel = {
    enable = true;
    enableCli = true; # Enables command-line tool for runtime parameter adjustment
    parameters = {
      mode = "linear";          # Maccel doesn't have a "jump" mode, but we can simulate it in linear mode with a very high acceleration
      sensMultiplier = 0.8;     # Your baseline sensitivity (Low Sense)
      acceleration = 1000.0;    # Extremely high acceleration to create an instant "jump"
      offset = 15.0;            # Your custom offset (speed before the jump). Adjust this to 10.0 or 15.0 as needed.
      outputCap = 1.5;          # The limit (High Sense) it jumps to
    };
  };
}
