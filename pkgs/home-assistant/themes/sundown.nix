{ fetchFromGitHub, buildTheme }:
buildTheme {
  pname = "hass-theme-sundown";
  version = "unstable-2020-07-29";

  src = fetchFromGitHub {
    owner = "am80l";
    repo = "sundown";
    rev = "bdfa827a2d3e524dae9637724053bf19567bbe5b";
    hash = "sha256-PpqufsjWukAM/gQpet/m+n2+nQQWGVeow6F4yXI+oG8=";
  };
}
