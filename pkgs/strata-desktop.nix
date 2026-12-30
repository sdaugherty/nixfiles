{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "strata-desktop";
  version = "0.2.47";

  src = fetchurl {
    url = "https://github.com/Niko1221/Strata/releases/download/v${version}/Strata-${version}-linux-x86_64.AppImage";
    hash = "sha256-UemT7F9QWi2uuioB1tn834TzgZFS/h4J240TsDK3khg=";
  };

  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm444 ${appimageContents}/usr/share/applications/Strata.desktop \
      $out/share/applications/Strata.desktop
    install -Dm444 ${appimageContents}/usr/share/icons/hicolor/512x512/apps/strata-desktop.png \
      $out/share/icons/hicolor/512x512/apps/strata-desktop.png
  '';

  meta = {
    description = "Desktop interface for running local language models with Strata";
    homepage = "https://github.com/Niko1221/Strata";
    changelog = "https://github.com/Niko1221/Strata/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "strata-desktop";
    platforms = [ "x86_64-linux" ];
  };
}
