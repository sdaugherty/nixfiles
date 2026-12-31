{ pkgs ? import <nixpkgs> {
    overlays = [ (import ../../pkgs/libquotient/overlay.nix) ];
  }
}:

pkgs.mkShell {
  inputsFrom = [ pkgs.kdePackages.neochat ];

  packages = with pkgs; [
    # Extra dependencies required by NeoChat master beyond nixpkgs's neochat
    icu
    pkg-config
    kdePackages.kirigami-app-components
    kdePackages.qthttpserver
    kdePackages.qtmultimedia
    kdePackages.qtsvg
    kdePackages.kdoctools
  ];

  shellHook = ''
    echo "NeoChat development environment"
    echo "CMake: $(cmake --version | head -n1)"
    echo "Qt: $(qmake6 -query QT_VERSION)"
  '';
}
