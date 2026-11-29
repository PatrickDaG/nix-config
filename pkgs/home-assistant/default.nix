final: prev:
let
  buildTheme = prev.callPackage ./build-theme.nix { };
  callTheme = path: prev.callPackage path { inherit buildTheme; };
  callIntegration = path: prev.home-assistant.python3Packages.callPackage path { };
  another-mvg-card = prev.callPackage ./lovelace/another-mvg.nix {
    inherit (final.home-assistant-custom-components) another_mvg;
  };
in
{
  hass-theme-catppuccin = callTheme ./themes/catppuccin.nix;
  hass-theme-caule = callTheme ./themes/caule.nix;
  hass-theme-cyberpunk = callTheme ./themes/cyberpunk.nix;
  hass-theme-graphite = callTheme ./themes/graphite.nix;
  hass-theme-metrology = callTheme ./themes/metrology.nix;
  hass-theme-sundown = callTheme ./themes/sundown.nix;
  hass-theme-synthwave = callTheme ./themes/synthwave.nix;

  home-assistant-custom-components = prev.home-assistant-custom-components // {
    another_mvg = callIntegration ./integrations/another_mvg.nix;
    bambu-lab = callIntegration ./integrations/bambu-lab.nix;
    solaredge-modbus = callIntegration ./integrations/solaredge-modbus.nix;
  };

  home-assistant-custom-lovelace-modules = prev.home-assistant-custom-lovelace-modules // {
    another_mvg_1 = another-mvg-card;
    another_mvg_2 = another-mvg-card.override {
      entrypoint = "content-card-another-mvg-big.js";
    };
    another_mvg_3 = another-mvg-card.override {
      entrypoint = "content-card-another-mvg-livemap.js";
    };
  };
}
