{ fetchFromGitHub, buildTheme }:
buildTheme {
  pname = "hass-theme-synthwave";
  version = "unstable-2025-01-13";

  src = fetchFromGitHub {
    owner = "bbbenji";
    repo = "synthwave-hass";
    rev = "332617a96c3325dd845f90ff79f2a1f995a5006b";
    hash = "sha256-zi6VNhKUlqy4VAMMqGL09V6RdIKxikkkEPp3+GyYhmg=";
  };
}
