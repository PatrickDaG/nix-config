{ fetchFromGitHub, stdenvNoCC }:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "yt-dlp-get-pot";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "coletdjnz";
    repo = "yt-dlp-get-pot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MtQFXWJByo/gyftMtywCCfpf8JtldA2vQP8dnpLEl7U=";
  };

  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/yt-dlp/plugins/yt-dlp-get-pot"
    cp -r yt_dlp_plugins "$out/share/yt-dlp/plugins/yt-dlp-get-pot/"
    runHook postInstall
  '';
})
