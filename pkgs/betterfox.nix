{ fetchFromGitHub, stdenvNoCC }:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "betterfox";
  version = "154.0";

  src = fetchFromGitHub {
    owner = "yokoffing";
    repo = "Betterfox";
    tag = finalAttrs.version;
    hash = "sha256-mIP/WcXUcGrJsWCJzR4zqPOmt0BbbpTZVaN/MbIwBbw=";
  };

  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out/share/betterfox" ./*.js
    runHook postInstall
  '';
})
