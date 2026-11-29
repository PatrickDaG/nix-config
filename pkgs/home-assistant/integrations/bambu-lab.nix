{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
  beautifulsoup4,
}:
let
  attrs = rec {
    owner = "greghesp";
    domain = "bambu_lab";
    version = "2.4.1";

    src = fetchFromGitHub {
      inherit owner;
      repo = "ha-bambulab";
      tag = "v${version}";
      hash = "sha256-yMWlv7sjhi5r7ZRKRF4z71VBDVWridMKDrwlW3U5oC4=";
    };

    dependencies = [ beautifulsoup4 ];

    meta = {
      description = "Bambu Lab integration for Home Assistant";
      homepage = "https://github.com/greghesp/ha-bambulab";
      license = lib.licenses.mit;
    };
  };
in
buildHomeAssistantComponent attrs
# Keep the version's source position in this file for nix-update.
// builtins.intersectAttrs { version = null; } attrs
