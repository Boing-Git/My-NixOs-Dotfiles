{ config, pkgs, lib, ... }:

{
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  networking.networkmanager.wifi.powersave = false;
  networking.networkmanager.wifi.macAddress = "preserve";
  hardware.enableRedistributableFirmware = true;
  hardware.wirelessRegulatoryDatabase = true;
  boot.extraModprobeConfig = ''
    options cfg80211 ieee80211_regdom="IN"
  '';

  networking.networkmanager.settings = {
    device = {
      "wifi.scan-rand-mac-address" = "no";
    };
    connection = {
      # Disable background Wi-Fi scans and power saving to prevent radio channel hopping and ping spikes
      "wifi.bgscan" = "";
      "wifi.powersave" = 2;
    };
  };

  networking.firewall = {
    enable = true;
    # Open ports for Sunshine / Moonlight, plus 8000 for the aMAZEd game server (serve.py)
    allowedTCPPorts = [ 8000 4242 ];
    allowedUDPPorts = [ 47998 47999 48000 48002 48010 ];
    allowedUDPPortRanges = [ { from = 48100; to = 48110; } ];
  };
}
