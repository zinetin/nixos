{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
  autoPatchelfHook,
  wrapGAppsHook3,
  alsa-lib,
  cairo,
  dbus,
  gdk-pixbuf,
  glib,
  glib-networking,
  gst_all_1,
  gtk3,
  libayatana-appindicator,
  libsoup_3,
  webkitgtk_4_1,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "monochrome-desktop";
  version = "2.0.55";

  src = appimageTools.extract {
    inherit (finalAttrs) pname version;
    src = fetchurl {
      url = "https://github.com/monochrome-music/desktop-app/releases/download/v${finalAttrs.version}/Monochrome.Desktop_${finalAttrs.version}_amd64.AppImage";
      hash = "sha256-Pq8r4/IGswAFNKKgnwy6C9L2n/32Ukur1YZDRi1ZOgQ=";
    };
  };

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    cairo
    dbus
    gdk-pixbuf
    glib
    glib-networking # HTTPS inside the web view
    gtk3
    libsoup_3
    (lib.getLib stdenv.cc.cc)
    webkitgtk_4_1
  ]
  # audio/video playback inside the web view
  ++ (with gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
    gst-libav
  ]);

  # loaded at runtime for the tray icon
  runtimeDependencies = [ libayatana-appindicator ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  # Only the app itself is installed; the old libraries bundled in the
  # AppImage are left behind in favour of the ones from nixpkgs.
  installPhase = ''
    runHook preInstall
    install -Dm755 usr/bin/monochromedesktop $out/bin/monochromedesktop
    install -Dm644 "usr/share/applications/Monochrome Desktop.desktop" \
      $out/share/applications/monochromedesktop.desktop
    mkdir -p $out/share/icons
    cp -r usr/share/icons/hicolor $out/share/icons/
    runHook postInstall
  '';

  meta = {
    description = "Desktop version of the Monochrome music streaming web app";
    homepage = "https://github.com/monochrome-music/desktop-app";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "monochromedesktop";
  };
})
