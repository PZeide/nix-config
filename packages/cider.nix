{
  lib,
  stdenv,
  fetchurl,
  zstd,
  makeWrapper,
  autoPatchelfHook,
  libGL,
  glib,
  nss,
  nspr,
  dbus,
  at-spi2-atk,
  cups,
  gtk3,
  pango,
  cairo,
  libx11,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxcb,
  mesa,
  expat,
  libxkbcommon,
  alsa-lib,
}:
stdenv.mkDerivation rec {
  pname = "cider";
  version = "4.1.0";

  src = fetchurl {
    url = "https://repo.cider.sh/arch/x64/cider-v${version}-x64.pkg.tar.zst";
    hash = "sha256-z7/T8SH0KnOg7+2FHgXBt91K7D/p0z9sJBeqrDfcfrc=";
  };

  nativeBuildInputs = [
    zstd
    makeWrapper
    autoPatchelfHook
  ];

  buildInputs = [
    glib # libgobject-2.0.so.0, libglib-2.0.so.0, libgio-2.0.so.0,
    nss # libnss3.so, libnssutil3.so, libsmime3.so
    nspr # libnspr4.so
    dbus.lib # libdbus-1.so.3
    at-spi2-atk # libatk-1.0.so.0, libatk-bridge-2.0.so.0, libatspi.so.0
    cups.lib # libcups.so.2
    gtk3 # libgtk-3.so.0
    pango # libpango-1.0.so.0
    cairo # libcairo.so.2
    libx11 # libX11.so.6, libX11-xcb.so.1
    libxcomposite # libXcomposite.so.1
    libxdamage # libXdamage.so.1
    libxext # libXext.so.6
    libxfixes # libXfixes.so.3
    libxrandr # libXrandr.so.2
    mesa # libgbm.so.1
    expat # libexpat.so.1
    libxcb # libxcb.so.1
    libxkbcommon # libxkbcommon.so.0
    alsa-lib # libasound.so.2
  ];

  runtimeDependencies = [
    libGL
  ];

  appendRunpaths = [
    "${libGL}/lib"
  ];

  installPhase = ''
    runHook preInstall

    # The x86_64 Arch package bundles Koffi binaries for every supported OS.
    koffiBuild=lib/cider/resources/app.asar.unpacked/dist/main/node_modules/koffi/build/koffi
    find "$koffiBuild" -mindepth 1 -maxdepth 1 -type d ! -name linux_x64 -exec rm -r -- {} +

    mkdir -p $out/{lib,share}

    cp -r lib/cider $out/lib
    chmod a+w $out/lib/cider

    cp -r share/pixmaps $out/share

    mkdir -p $out/share/applications
    install -m644 share/applications/cider.desktop $out/share/applications/cider.desktop
    substituteInPlace "$out/share/applications/cider.desktop" \
      --replace-fail "StartupWMClass=Cider" "StartupWMClass=sh.cider.cider"

    runHook postInstall
  '';

  postInstall = ''
    wrapProgram $out/lib/cider/Cider \
       --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
       --add-flags "--no-sandbox --disable-gpu-sandbox"

    mkdir $out/bin
    ln -sf $out/lib/cider/Cider $out/bin/${pname}
  '';

  meta = {
    description = "A cross-platform Apple Music experience built on Vue.js and written from the ground up with performance in mind.";
    homepage = "https://cider.sh";
    mainProgram = "cider";
    license = lib.licenses.unfree;
    platforms = ["x86_64-linux"];
  };
}
