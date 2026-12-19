{
  config,
  globals,
  lib,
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

  globals.services = {
    homeassistant-patricknix.host = config.node.name;
    matter-patricknix.host = config.node.name;
  };

  environment.persistence."/persist".directories = [
    {
      directory = config.services.home-assistant.configDir;
      user = "hass";
      group = "hass";
      mode = "0700";
    }
    {
      directory = "/var/lib/private/matterjs-server";
      mode = "0700";
    }
  ];

  # Accept the route to the Thread mesh advertised by the host on the LAN.
  systemd.network.networks."10-mv-house" = {
    networkConfig.IPv6AcceptRA = true;
    ipv6AcceptRAConfig.UseRoutePrefix = true;
  };

  services.matterjs-server = {
    enable = true;
    # Keep loopback working for Home Assistant; peer firewall rules gate remote access.
    listenAddress = "0.0.0.0";
    extraArgs = [
      "--primary-interface=mv-house"
      "--ble-proxy"
    ];
  };
  systemd.services.matterjs-server.before = [ "home-assistant.service" ];

  globals.wireguard.services-flat.hosts.${config.node.name}.firewallRuleForNode = {
    patricknix.allowedTCPPorts = [ 5580 ];
    patricknix-nginx.allowedTCPPorts = [
      8123
      5580
    ];
  };
  networking.nftables.firewall.rules.mdns = {
    from = [ "untrusted" ];
    to = [ "local" ];
    allowedUDPPorts = [ 5353 ];
  };

  services.home-assistant = {
    extraComponents = [
      "matter"
      "otbr"
      "thread"
      "wake_on_lan"
    ];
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

  users.users.hass.extraGroups = [ "dialout" ];

  systemd.services.home-assistant.preStart = lib.mkBefore ''
    touch ${config.services.home-assistant.configDir}/{automations,scenes,scripts}.yaml
  '';
}
