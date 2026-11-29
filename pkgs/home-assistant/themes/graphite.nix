{ fetchFromGitHub, buildTheme }:
buildTheme {
  pname = "hass-theme-graphite";
  version = "2.7.6";

  src = fetchFromGitHub {
    owner = "TilmanGriesel";
    repo = "graphite";
    rev = "bce4342b9f2423a14a09af703f6d22f9660d764e";
    hash = "sha256-ZniV5Sw00ml1AaPx7oQZ1oorj01TLamrZV/a2wS8jVg=";
  };
}
