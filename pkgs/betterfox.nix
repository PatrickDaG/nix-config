{ fetchFromGitHub, stdenvNoCC }:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "betterfox";
  version = "142.0";

  src = fetchFromGitHub {
    owner = "yokoffing";
    repo = "Betterfox";
    tag = finalAttrs.version;
    hash = "sha256-3xvZAMPdGfj8w2AaepWW5xAX05Ry+pN8peLMORKNTIc=";
  };

  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out/share/betterfox" ./*.js
    runHook postInstall
  '';
})
