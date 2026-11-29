{ fetchFromGitHub, buildTheme }:
buildTheme {
  pname = "hass-theme-cyberpunk";
  version = "unstable-2022-03-07";

  src = fetchFromGitHub {
    owner = "flejz";
    repo = "hass-cyberpunk-2077-theme";
    rev = "78077ad6298a5bbbc8de4c72858b43cedebaae12";
    hash = "sha256-gSlykxPBKji7hAX9E2L7dDtK3zNcRvRjCq2+apgMjFg=";
  };
}
