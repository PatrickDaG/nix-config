{ config, ... }:
let
  port = 3005;
in
{
  globals.services.homebox.host = config.node.name;
  globals.wireguard.services.hosts.${config.node.name}.firewallRuleForNode.elisabeth-nginx.allowedTCPPorts =
    [ port ];

  services.homebox = {
    enable = true;
    settings = {
      HBOX_WEB_PORT = toString port;
      # Disable registration after creating the first account.
      HBOX_OPTIONS_ALLOW_REGISTRATION = "true";
    };
  };

  environment.persistence."/persist".directories = [
    {
      directory = "/var/lib/homebox";
      user = "homebox";
      group = "homebox";
      mode = "750";
    }
  ];
}
