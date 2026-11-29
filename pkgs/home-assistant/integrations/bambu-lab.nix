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
    version = "2.3.0";

    src = fetchFromGitHub {
      inherit owner;
      repo = "ha-bambulab";
      tag = "v${version}";
      hash = "sha256-FqN+CKS17fv3f3AoqUxEGhjLXvTIWRcDPmrOHWLEpiI=";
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
