# QuantumLauncher (Minecraft). Not in nixpkgs. Upstream's prebuilt release binary, patched to run
# on NixOS, so updates are a download, never a Rust build. Bump with pkgs/update.
{ lib, stdenv, fetchurl, autoPatchelfHook, makeWrapper, makeDesktopItem, copyDesktopItems
, libgcc, wayland, libxkbcommon, libGL, vulkan-loader, libx11, libxcursor, libxi, libxrandr }:

stdenv.mkDerivation rec {
  pname = "quantumlauncher";
  version = "0.5.1";

  src = fetchurl {
    url = "https://github.com/Mrmayman/quantumlauncher/releases/download/v${version}/quantum_launcher_linux_x86_64.tar.gz";
    hash = "sha256-JrVkeV+cjGfKK72nFW1d+M3Cpd/rmHMNvM+QRlxgBSo=";
  };
  icon = fetchurl {
    url = "https://raw.githubusercontent.com/Mrmayman/quantumlauncher/v${version}/assets/icon/256x256/ql_logo.png";
    hash = "sha256-UeIO8eDDcShSO+YK5QB2lO+wkUuPCXor4b0kBVdo358=";
  };
  sourceRoot = ".";

  nativeBuildInputs = [ autoPatchelfHook makeWrapper copyDesktopItems ];
  buildInputs = [ libgcc ];

  desktopItems = [
    (makeDesktopItem {
      name = "quantum-launcher";
      desktopName = "Quantum Launcher";
      comment = "A simple, powerful Minecraft launcher";
      exec = "quantum-launcher";
      icon = "quantum-launcher";
      categories = [ "Game" ];
    })
  ];

  # The window/GPU libraries are dlopen'd, so they go on the library path (same as upstream's
  # own Nix package). Minecraft's Java inherits it, which LWJGL needs too.
  installPhase = ''
    runHook preInstall
    install -Dm755 quantum_launcher $out/bin/quantum-launcher
    install -Dm644 ${icon} $out/share/icons/hicolor/256x256/apps/quantum-launcher.png
    wrapProgram $out/bin/quantum-launcher --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [
      wayland libxkbcommon libGL vulkan-loader
      libx11 libxcursor libxi libxrandr
    ]}
    runHook postInstall
  '';

  meta.mainProgram = "quantum-launcher";
}
