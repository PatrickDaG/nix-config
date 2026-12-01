{
  config,
  globals,
  lib,
  ...
}:
let
  cfg = config.services.zigbee2mqtt;
  networkKey = "${cfg.dataDir}/network-key.yaml";
  mqttCredentials = "/run/zigbee2mqtt/mqtt.yaml";
in
{
  globals.services.zigbee2mqtt-patricknix.host = config.node.name;
  globals.wireguard.services-flat.hosts.${config.node.name}.firewallRuleForNode.patricknix-nginx.allowedTCPPorts =
    [
      cfg.settings.frontend.port
    ];

  services.zigbee2mqtt = {
    enable = true;
    settings = {
      advanced = {
        channel = 25;
        network_key = "!${networkKey} network_key";
      };
      homeassistant.enabled = true;
      mqtt = {
        server = "mqtt://127.0.0.1:1883";
        user = "home_assistant";
        password = "!${mqttCredentials} password";
      };
      serial = {
        adapter = "ember";
        port = "/dev/zigbee";
        baudrate = 115200;
        rtscts = false; # ZBDongle-E uses software flow control.
      };
      frontend = {
        enabled = true;
        host = globals.wireguard.services-flat.hosts.${config.node.name}.ipv4;
        port = 8080;
      };
    };
  };

  systemd.services.zigbee2mqtt = {
    wants = [
      "mosquitto.service"
      "network-online.target"
    ];
    after = [
      "mosquitto.service"
      "network-online.target"
    ];
    serviceConfig = {
      LoadCredential = "mqtt-password:${config.age.secrets.mosquitto-pw-home_assistant.path}";
      RuntimeDirectory = "zigbee2mqtt";
      RuntimeDirectoryMode = "0700";
    };
    preStart = ''
      # The agenix alnum generator produces a single YAML-safe password.
      printf 'password: "%s"\n' "$(<"$CREDENTIALS_DIRECTORY/mqtt-password")" > ${mqttCredentials}

      # Keep the generated key outside the configuration that NixOS rewrites on every start.
      if [[ ! -e ${networkKey} ]]; then
        printf 'network_key: GENERATE\n' > ${networkKey}
      fi
    '';
  };

  # Override the upstream ID (317), which is already reserved for build here.
  ids.uids.zigbee2mqtt = lib.mkForce config.users.deterministicIds.zigbee2mqtt.uid;
  ids.gids.zigbee2mqtt = lib.mkForce config.users.deterministicIds.zigbee2mqtt.gid;

  environment.persistence."/persist".directories = [
    {
      directory = cfg.dataDir;
      user = "zigbee2mqtt";
      group = "zigbee2mqtt";
      mode = "0700";
    }
  ];
}
