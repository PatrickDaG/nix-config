{
  config,
  globals,
  lib,
  nodes,
  pkgs,
  ...
}:
let
  dashboard = (pkgs.formats.yaml { }).generate "kiosk-dashboard.yaml" {
    views = [
      {
        title = "Kitchen";
        cards = [
          {
            type = "button";
            name = "Home Assistant";
            icon = "mdi:home-assistant";
            tap_action = {
              action = "navigate";
              navigation_path = "/lovelace/0";
            };
          }
          {
            type = "button";
            name = "Mealie";
            icon = "mdi:book-open-variant";
            tap_action = {
              action = "url";
              url_path = "https://${globals.services.mealie.domain}/";
            };
          }
        ];
      }
    ];
  };
in
{
  imports = [ ../../config/services/homeassistant-common.nix ];

  # For MQTT integration setup in the UI; only root needs to read this file.
  age.secrets.mosquitto-pw-home_assistant = {
    inherit (nodes.patricknix-mosquitto.config.age.secrets.mosquitto-pw-home_assistant) rekeyFile;
  };

  globals.services.homeassistant-patricknix.host = config.node.name;

  environment.persistence."/persist".directories = [
    {
      directory = config.services.home-assistant.configDir;
      user = "hass";
      group = "hass";
      mode = "0700";
    }
  ];

  globals.wireguard.services-flat.hosts.${config.node.name} = {
    firewallRuleForNode.patricknix-nginx.allowedTCPPorts = [ 8123 ];
  };
  networking.nftables.firewall.rules.mdns = {
    from = [ "untrusted" ];
    to = [ "local" ];
    allowedUDPPorts = [ 5353 ];
  };

  services.home-assistant = {
    extraComponents = [ "wake_on_lan" ];
    customComponents = [ pkgs.home-assistant-custom-components.bambu-lab ];
    config = {
      wake_on_lan = { };
      homeassistant = {
        name = "patricknix";
        external_url = "https://${globals.services.homeassistant-patricknix.domain}";
        # Set the home location during onboarding, independently of the old instance.
      };
      http = {
        use_x_forwarded_for = true;
        trusted_proxies = [ globals.wireguard.services-flat.hosts.patricknix-nginx.ipv4 ];
      };
      lovelace.dashboards.kiosk-home = {
        mode = "yaml";
        title = "Kitchen";
        icon = "mdi:tablet-dashboard";
        show_in_sidebar = true;
        filename = dashboard;
      };
      "scene ui" = "!include scenes.yaml";
      "script ui" = "!include scripts.yaml";
    };
  };

  systemd.services.home-assistant.preStart = lib.mkBefore ''
    touch ${config.services.home-assistant.configDir}/{automations,scenes,scripts}.yaml
  '';
}
