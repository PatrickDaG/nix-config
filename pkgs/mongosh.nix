{
  stdenv,
  fetchurl,
  autoPatchelfHook,
  curl,
  libgcc,
  openssl,
  xz,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "mongosh";
  version = "2.8.2";

  src = fetchurl {
    url = "https://downloads.mongodb.com/compass/mongosh-${finalAttrs.version}-linux-x64.tgz";
    hash = "sha256-nkEtOLbaoTRawo1JnQf4Dooj4aBZO/bD4F9NLUdD6+s=";
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [
    curl
    libgcc
    openssl
    xz
  ];

  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 bin/mongosh "$out/bin/mongosh"
    runHook postInstall
  '';

  meta = {
    mainProgram = "mongosh";
    platforms = [ "x86_64-linux" ];
  };
})
