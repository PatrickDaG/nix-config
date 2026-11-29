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
  pname = "mongodb-server";
  version = "6.0.14";

  src = fetchurl {
    url = "https://fastdl.mongodb.org/linux/mongodb-linux-x86_64-ubuntu2204-${finalAttrs.version}.tgz";
    hash = "sha256-1MW3pVIffdxq63gY64ozM1erWM2ou2L8T+MTfG+ZPLg=";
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
    install -Dm755 bin/mongod "$out/bin/mongod"
    runHook postInstall
  '';

  meta = {
    mainProgram = "mongod";
    platforms = [ "x86_64-linux" ];
  };
})
