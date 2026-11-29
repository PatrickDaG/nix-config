{
  another_mvg,
  stdenvNoCC,
  entrypoint ? "content-card-another-mvg.js",
}:

stdenvNoCC.mkDerivation {
  pname = "another_mvg";
  inherit (another_mvg) version src;
  dontBuild = true;
  installPhase = ''
    mkdir -p $out
    cp ./custom_components/another_mvg/frontend/${entrypoint} $out
  '';
  inherit entrypoint;
}
