{
  config,
  globals,
  lib,
  ...
}:
let
  wg = globals.wireguard.services-flat.hosts;
  waitForWireguard = "systemd-networkd-wait-online@services-flat.service";
in
{
  age.secrets =
    lib.genAttrs
      [
        "mosquitto-pw-home_assistant"
        "mosquitto-pw-zigbee2mqtt"
      ]
      (_: {
        mode = "440";
        owner = "mosquitto";
        group = "mosquitto";
        generator.script = "alnum";
      });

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
              "read zigbee2mqtt/#"
              "write zigbee2mqtt/+/get/#"
              "write zigbee2mqtt/+/set/#"
              "write zigbee2mqtt/+/+/get/#"
              "write zigbee2mqtt/+/+/set/#"
              "write zigbee2mqtt/bridge/request/device/ota_update/update"
            ];
          };
          zigbee2mqtt = {
            passwordFile = config.age.secrets.mosquitto-pw-zigbee2mqtt.path;
            acl = [
              "read homeassistant/status"
              "readwrite homeassistant/+/+/config"
              "readwrite homeassistant/+/+/+/config"
              "readwrite zigbee2mqtt/#"
            ];
          };
        };
        settings.allow_anonymous = false;
      }
    ];
  };

  globals.wireguard.services-flat.hosts.${config.node.name}.firewallRuleForNode = {
    patricknix-homeassistant.allowedTCPPorts = [ 1883 ];
    patricknix-zigbee2mqtt.allowedTCPPorts = [ 1883 ];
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
