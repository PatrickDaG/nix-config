{
  stdenv,
  fetchFromGitHub,
  sqlite,
}:
stdenv.mkDerivation {
  pname = "zsh-histdb";
  version = "unstable-2026-09-18";
  src = fetchFromGitHub {
    owner = "larkery";
    repo = "zsh-histdb";
    rev = "27b719a993414321135ddaf73f9a4ecf785bd8c5";
    hash = "sha256-w1HsIkhsB6iG6yFBpiNcyXPiuPprkoQ49wO1jfWRExs=";
  };
  patchPhase = ''
    substituteInPlace "sqlite-history.zsh" "histdb-migrate" "histdb-merge" \
    --replace-fail "sqlite3" "${sqlite}/bin/sqlite3"
  '';
  installPhase = ''
    mkdir -p $out
    cp -r * $out
  '';
}
