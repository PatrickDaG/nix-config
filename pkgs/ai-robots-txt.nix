{ fetchFromGitHub, stdenvNoCC }:
stdenvNoCC.mkDerivation {
  pname = "ai-robots-txt";
  version = "unstable-2026-03-07";

  src = fetchFromGitHub {
    owner = "ai-robots-txt";
    repo = "ai.robots.txt";
    rev = "86d582b11cb651e2e5f0eb8a1fcabbcb7360181d";
    hash = "sha256-Q30JQoqzMgxfmh6KfZsPVkF83X9VOx9Hv2/7yQ04kYs=";
  };

  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm644 robots.txt "$out/share/ai-robots-txt/robots.txt"
    runHook postInstall
  '';
}
