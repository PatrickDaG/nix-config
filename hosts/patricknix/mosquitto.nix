{
  config,
  globals,
  ...
}:
let
  wg = globals.wireguard.services-flat.hosts;
  waitForWireguard = "systemd-networkd-wait-online@services-flat.service";
in
{
  age.secrets.mosquitto-pw-home_assistant = {
    mode = "440";
    owner = "mosquitto";
    group = "mosquitto";
    generator.script = "alnum";
  };

  services.mosquitto = {
    enable = true;
    persistence = true;
    listeners = [
      {
        address = wg.${config.node.name}.ipv4;
        users = {
          home_assistant = {
            passwordFile = config.age.secrets.mosquitto-pw-home_assistant.path;
            acl = [
              "read homeassistant/+/+/config"
              "read homeassistant/+/+/+/config"
              "write homeassistant/status"
            ];
          };
        };
        settings.allow_anonymous = false;
      }
    ];
  };

  globals.wireguard.services-flat.hosts.${config.node.name}.firewallRuleForNode = {
    patricknix-homeassistant.allowedTCPPorts = [ 1883 ];
  };
  systemd.services.mosquitto = {
    wants = [ waitForWireguard ];
    after = [ waitForWireguard ];
  };

  environment.persistence."/persist".directories = [
    {
      directory = "/var/lib/mosquitto";
      user = "mosquitto";
      group = "mosquitto";
      mode = "0700";
    }
  ];
}
