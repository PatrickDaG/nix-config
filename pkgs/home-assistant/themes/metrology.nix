{ fetchFromGitHub, buildTheme }:
buildTheme {
  pname = "hass-theme-metrology";
  version = ".2.0";

  src = fetchFromGitHub {
    owner = "Madelena";
    repo = "Metrology-for-Hass";
    rev = "3e858768d5afba3f83de0d3fe836336cb20f11ea";
    hash = "sha256-IBKIB5KandpjWyVQYXuUvTL3gHHjTLr7saskkqq3A0w=";
  };
}
