# Claude's desktop app: Anthropic's own Linux beta (https://code.claude.com/docs/en/desktop-linux), which they
# make for Debian only. It runs unchanged in a Debian-like environment, so there is nothing to patch per version.
# To update: `Version` and `SHA256` of the last entry in
# https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages
{ lib, stdenvNoCC, fetchurl, dpkg, buildFHSEnv, OVMF }:
let
  version = "20.3155.1";

  app = stdenvNoCC.mkDerivation {
    pname = "claude-desktop-app";
    inherit version;
    src = fetchurl {
      url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${version}_amd64.deb";
      sha256 = "b4182c37a38a98a48b48e0d578f4a5af97ec6994f9dc590a3487ee0ec4276a82";
    };
    nativeBuildInputs = [ dpkg ];
    unpackPhase = "dpkg-deb --fsys-tarfile $src | tar -x --no-same-permissions";
    installPhase = "mkdir -p $out && cp -a usr/lib usr/share $out/";
    dontFixup = true;
  };
in
buildFHSEnv {
  pname = "claude-desktop";
  inherit version;
  runScript = "${app}/lib/claude-desktop/claude-desktop";

  targetPkgs = pkgs: with pkgs; [
    alsa-lib at-spi2-core cairo cups dbus expat fontconfig freetype gdk-pixbuf glib gtk3 libayatana-appindicator
    libcap_ng libdrm libgbm libGL libnotify libpulseaudio libseccomp libsecret libuuid libva libxkbcommon mesa nspr
    nss pango pipewire stdenv.cc.cc.lib systemd vulkan-loader wayland
    libx11 libxcb libxcomposite libxcursor libxdamage libxext libxfixes libxi libxrandr libxrender libxscrnsaver libxtst
    bashInteractive coreutils curl git trash-cli xdg-utils
    qemu_kvm virtiofsd # Cowork's virtual machine
  ];
  # (the firmware for that machine, where Debian has it)
  extraBuildCommands = ''
    mkdir -p $out/usr/share/OVMF
    ln -s ${OVMF.fd}/FV/OVMF_CODE.fd $out/usr/share/OVMF/OVMF_CODE_4M.fd
    ln -s ${OVMF.fd}/FV/OVMF_VARS.fd $out/usr/share/OVMF/OVMF_VARS_4M.fd
  '';
  extraInstallCommands = ''
    mkdir -p $out/share
    ln -s ${app}/share/applications ${app}/share/icons $out/share/
  '';

  meta = {
    description = "Claude's desktop app (Anthropic's Linux beta)";
    homepage = "https://code.claude.com/docs/en/desktop-linux";
    license = lib.licenses.unfree;
    mainProgram = "claude-desktop";
    platforms = [ "x86_64-linux" ];
  };
}
