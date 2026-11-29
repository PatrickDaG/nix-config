{ fetchFromGitHub, buildTheme }:
buildTheme {
  pname = "hass-theme-caule";
  version = ".1.3.3";

  src = fetchFromGitHub {
    owner = "ricardoquecria";
    repo = "caule-themes-pack-1";
    rev = "0ec8a4b7acf63d8618bcf2fdd968d6256e998acb";
    hash = "sha256-biNz3ZO3nFfEgchoPu9M3lXiTj9BDxkUaZiCNq0Jy8M=";
  };
}
