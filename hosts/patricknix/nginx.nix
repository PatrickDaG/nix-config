{
  config,
  globals,
  ...
}:
let
  matter = globals.services.matter-patricknix;
  matterUpstream = "http://${globals.wireguard.services-flat.hosts.${matter.host}.ipv4}:5580";
in
{
  globals.wireguard = {
    users.hosts.${config.node.name}.firewallRuleForAll.allowedTCPPorts = [
      80
      443
    ];
    services-flat.hosts.${config.node.name} = { };
  };

  # nginx only binds to the WireGuard addresses, so wait for them during boot.
  systemd.services.nginx = {
    wants = [ "systemd-networkd-wait-online@users.service" ];
    after = [ "systemd-networkd-wait-online@users.service" ];
  };

  services.nginx = {
    enable = true;
    recommendedSetup = true;
    # Never listen on the house LAN or service WireGuard network.
    defaultListenAddresses = [
      globals.wireguard.users.hosts.${config.node.name}.ipv4
      "[${globals.wireguard.users.hosts.${config.node.name}.ipv6}]"
    ];

    upstreams = {
      homeassistant-patricknix = {
        servers."${
          globals.wireguard.services-flat.hosts.${globals.services.homeassistant-patricknix.host}.ipv4
        }:8123" =
          { };
        extraConfig = ''
          zone homeassistant-patricknix 64k;
          keepalive 5;
        '';
      };
      esphome-patricknix = {
        servers."${
          globals.wireguard.services-flat.hosts.${globals.services.esphome-patricknix.host}.ipv4
        }:3001" =
          { };
        extraConfig = ''
          zone esphome-patricknix 64k;
          keepalive 5;
        '';
      };
    };

    virtualHosts.${globals.services.homeassistant-patricknix.domain} = {
      forceSSL = true;
      useACMEHost = "web";
      locations."/" = {
        proxyPass = "http://homeassistant-patricknix";
        proxyWebsockets = true;
        X-Frame-Options = "SAMEORIGIN";
      };
      extraConfig = ''
        client_max_body_size 500M;
      '';
    };

    virtualHosts.${matter.domain} = {
      forceSSL = true;
      useACMEHost = "web";
      locations = {
        "/".proxyPass = matterUpstream;
        "= /ws" = {
          proxyPass = matterUpstream;
          proxyWebsockets = true;
          # The Matter.js API has no login; only allow this dashboard to open browser sessions.
          extraConfig = ''
            if ($http_origin != "https://${matter.domain}") {
              return 403;
            }
          '';
        };
        "/ble".return = "404";
      };
    };

    virtualHosts.${globals.services.esphome-patricknix.domain} = {
      forceSSL = true;
      useACMEHost = "web";
      locations = {
        "/" = {
          proxyPass = "http://esphome-patricknix";
          proxyWebsockets = true;
          X-Frame-Options = "SAMEORIGIN";
        };
      };
      extraConfig = ''
        client_max_body_size 500M;
      '';
    };
  };

  age.secrets.cloudflare_token_acme = {
    rekeyFile = config.node.secretsDir + "/cloudflare_api_token.age";
    mode = "440";
    group = "acme";
  };
  security.acme = {
    acceptTerms = true;
    defaults = {
      email = globals.accounts.email."1".address;
      dnsProvider = "cloudflare";
      # Bypass system DNS caches when checking short-lived ACME challenge records.
      dnsResolver = "1.1.1.1:53";
      reloadServices = [ "nginx" ];
      credentialFiles = {
        "CF_DNS_API_TOKEN_FILE" = config.age.secrets.cloudflare_token_acme.path;
        "CF_ZONE_API_TOKEN_FILE" = config.age.secrets.cloudflare_token_acme.path;
      };
    };
    certs.web = {
      domain = globals.domains.web;
      extraDomainNames = [ "*.${globals.domains.web}" ];
    };
  };
  users.groups.acme.members = [ "nginx" ];
  environment.persistence."/state".directories = [
    {
      directory = "/var/lib/acme";
      user = "acme";
      group = "acme";
      mode = "0755";
    }
  ];
}
