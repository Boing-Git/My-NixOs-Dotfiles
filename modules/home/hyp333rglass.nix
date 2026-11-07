{
  lib,
  fetchFromGitHub,
  pkg-config,
  wayland-scanner,
  hyprland,
  hyprlandPlugins,
}:
hyprlandPlugins.mkHyprlandPlugin (finalAttrs: {
  pluginName = "hyprglass";
  version = "0.10.0-hyprland-0.57";

  # Hyprland plugins must match the compositor's internal API/ABI. This is the tip of upstream's
  # "hyprland-0.57" branch (hyprnux/hyprglass), pinned for Hyprland 0.57.x. v0.10.0 targeted 0.56.2.
  src = fetchFromGitHub {
    owner = "hyprnux";
    repo = "hyprglass";
    rev = "dc00c628623e5e504b363e26dd489ee766d2fa12";
    hash = "sha256-z1ICVfSHI+6MqG0eybXXGCtetwAaPj5yeRbJEzZCxGo=";
  };

  nativeBuildInputs = [ pkg-config wayland-scanner ];

  buildInputs = [ ];

  buildPhase = ''
    make all
  '';

  installPhase = ''
    mkdir -p $out/lib
    cp hyprglass.so $out/lib/libhyprglass.so
  '';

  meta = {
    homepage = "https://github.com/hyprnux/hyprglass";
    description = "Liquid Glass plugin for Hyprland";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
  };
})
