{ pkgs, fetchurl }:
let
  name = "awakened-poe-trade";
  version = "3.30.102";
  description = "Path of Exile trading app for price checking";
  desktopEntry = pkgs.writeText "awakened-poe.desktop" ''
    [Desktop Entry]
    Type=Application
    Version=${version}
    Name=Awakened PoE Trade
    GenericName=${description}
    Icon=/share/applications/awakened-poe-trade.png
    Exec=${name}
    Terminal=false
    Categories=Game
  '';
  file = "Awakened-PoE-Trade-${version}.AppImage";

  icon = pkgs.fetchurl {
    url = "https://web.poecdn.com/image/Art/2DItems/Currency/TransferOrb.png";
    sha256 = "sha256-llr7i9D8zaEN+P8894MQvnUwQrysxhOLcLH73FPLHtY=";
  };
in
pkgs.appimageTools.wrapType2 {
  pname = name;
  inherit version;
  src = fetchurl {
    url = "https://github.com/SnosMe/awakened-poe-trade/releases/download/v${version}/${file}";
    hash = "sha256-h/hTWuuvFvHX+lvFSWc8rAd5Eeylp3eZBDzWkWu7zGM=";
  };

  extraInstallCommands = ''
    mkdir -p $out/share/applications
    cp ${icon} $out/share/applications/awakened-poe-trade.png
    cp ${desktopEntry} $out/share/applications/${name}.desktop
    substituteInPlace $out/share/applications/awakened-poe-trade.desktop --replace /share/ $out/share/
  '';
}
