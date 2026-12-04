# Metrolist (YouTube Music client). Not in nixpkgs. Upstream's AppImage, wrapped, with its
# launcher entry and icon. Bump with pkgs/update.
{ appimageTools, fetchurl, glib-networking }:

let
  pname = "metrolist";
  version = "14.1.0";
  src = fetchurl {
    url = "https://github.com/MetrolistGroup/Metrolist/releases/download/v${version}/metrolist-desktop-linux-x64-${version}.AppImage";
    hash = "sha256-MMhlR9fxrkqhaEVaybtRp9auyraMzXArB6NyXsCa8D0=";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;
  # The Google sign-in is a WebKitGTK view the app dlopens from the system (webkit2gtk-4.1,
  # libsoup 3), not bundled in the AppImage. glib-networking gives it TLS.
  extraPkgs = pkgs: with pkgs; [ webkitgtk_4_1 libsoup_3 gtk3 glib-networking ];
  profile = ''
    export GIO_EXTRA_MODULES=${glib-networking}/lib/gio/modules
  '';
  extraInstallCommands = ''
    install -Dm644 ${contents}/Metrolist.desktop $out/share/applications/metrolist.desktop
    substituteInPlace $out/share/applications/metrolist.desktop --replace-fail 'Exec=Metrolist' 'Exec=metrolist'
    install -Dm644 ${contents}/Metrolist.png $out/share/icons/hicolor/512x512/apps/Metrolist.png
  '';
}
