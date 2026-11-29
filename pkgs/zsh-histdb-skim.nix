{
  rustPlatform,
  sqlite,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage rec {
  pname = "zsh-histd-skim";
  version = "0.9.7";
  buildInputs = [ sqlite ];
  src = fetchFromGitHub {
    owner = "m42e";
    repo = "zsh-histdb-skim";
    rev = "v${version}";
    hash = "sha256-+wxL95YLlGWLmLFmWETwziRYCtGhtfBXKQQIJQ/oxUk=";
  };
  cargoHash = "sha256-ljB00oZtXA18ukey1nRocmchI72N/DPQrQCEr1Ks13A=";
  postInstall = ''
    substituteInPlace zsh-histdb-skim-vendored.zsh \
    --replace-fail "zsh-histdb-skim" "$out/bin/zsh-histdb-skim"
    cp zsh-histdb-skim-vendored.zsh $out/zsh-histdb-skim.plugin.zsh
  '';
}
