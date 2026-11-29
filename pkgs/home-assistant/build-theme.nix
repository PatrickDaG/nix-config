{ stdenvNoCC }:
attrs:
stdenvNoCC.mkDerivation (
  {
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      destination="$out/share/home-assistant"
      mkdir -p "$destination"
      cp -r themes "$destination/"
      if [ -d www ]; then
        cp -r www "$destination/"
      fi
      runHook postInstall
    '';
  }
  // attrs
)
