{
  lib,
  fetchFromGitHub,
  buildHomeAssistantComponent,
  pymodbus,
}:

let
  attrs = rec {
    owner = "binsentsu";
    domain = "solaredge_modbus";
    version = "V2.3.0";

    src = fetchFromGitHub {
      inherit owner;
      repo = "home-assistant-solaredge-modbus";
      tag = "V${version}";
      hash = "sha256-AyWfgnaGwwxdP4SbX6WsxIkGZYGvwrapkgQTnX2EJMY=";
    };
    dependencies = [
      pymodbus
    ];
    # don't check the version constraint of pyemvue
    ignoreVersionRequirement = [
      "pymodbus"
    ];

    meta = with lib; {
      homepage = "https://github.com/hg1337/homeassistant-dwd";
      license = licenses.asl20;
      maintainers = with maintainers; [
        hexa
        emilylange
      ];
    };
  };
in
buildHomeAssistantComponent attrs
# Keep the version's source position in this file for nix-update.
// builtins.intersectAttrs { version = null; } attrs
