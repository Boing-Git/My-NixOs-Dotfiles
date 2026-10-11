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
  version = "0.10.0";

  # v0.6.4 doesn't build against Hyprland 0.56.x (internal API/ABI moved on, e.g. CCompositor's
  # window list and CMonitor's namespace). v0.10.0 is the release upstream pinned to Hyprland
  # 0.56.2 specifically (see hyprnux/hyprglass "hyprland-0.56" branch).
  src = fetchFromGitHub {
    owner = "hyprnux";
    repo = "hyprglass";
    rev = "v0.10.0";
    hash = "sha256-60nDpYUgPXue7iSWHb05goz95j0cNmBYAyhlpviu7K4=";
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
