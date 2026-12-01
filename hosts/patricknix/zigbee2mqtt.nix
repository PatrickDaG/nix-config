{
  config,
  globals,
  lib,
  nodes,
  ...
}:
let
  cfg = config.services.zigbee2mqtt;
  networkKey = "${cfg.dataDir}/network-key.yaml";
  mqttCredentials = "/run/zigbee2mqtt/mqtt.yaml";
  wg = globals.wireguard.services-flat.hosts;
  waitForWireguard = "systemd-networkd-wait-online@services-flat.service";
in
{
  globals.services.zigbee2mqtt-patricknix.host = config.node.name;
  globals.wireguard.services-flat.hosts.${config.node.name}.firewallRuleForNode.patricknix-nginx.allowedTCPPorts =
    [
      cfg.settings.frontend.port
    ];

  age.secrets.mosquitto-pw-zigbee2mqtt = {
    inherit (nodes.patricknix-mosquitto.config.age.secrets.mosquitto-pw-zigbee2mqtt) rekeyFile;
  };

  services.zigbee2mqtt = {
    enable = true;
    settings = {
      advanced = {
        channel = 25;
        network_key = "!${networkKey} network_key";
      };
      # Keep the effective topics in sync with the broker ACLs.
      homeassistant = {
        enabled = true;
        discovery_topic = "homeassistant";
        status_topic = "homeassistant/status";
      };
      mqtt = {
        base_topic = "zigbee2mqtt";
        server = "mqtt://${wg.patricknix-mosquitto.ipv4}:1883";
        user = "zigbee2mqtt";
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
        host = wg.${config.node.name}.ipv4;
        port = 8080;
      };
    };
  };

  systemd.services.zigbee2mqtt = {
    wants = [ waitForWireguard ];
    after = [ waitForWireguard ];
    serviceConfig = {
      LoadCredential = "mqtt-password:${config.age.secrets.mosquitto-pw-zigbee2mqtt.path}";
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
