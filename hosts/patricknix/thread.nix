{
  config,
  globals,
  lib,
  pkgs,
  ...
}:
let
  otbr = config.services.openthread-border-router;
  matterHost = globals.wireguard.services-flat.hosts.${globals.services.matter-patricknix.host};
  networkDependencies = [
    "systemd-networkd-wait-online@services-flat.service"
    "sys-subsystem-net-devices-lan\\x2dhouse.device"
  ];
in
{
  # Keep the Thread dataset and keys across reboots.
  environment.persistence."/persist".directories = [ "/var/lib/thread" ];

  services.openthread-border-router = {
    enable = true;
    backboneInterfaces = [ "lan-house" ];
    radio = {
      device = "/dev/serial/by-id/usb-SONOFF_SONOFF_Dongle_Plus_MG24_78b2c9a5738cf011985124b9d9065118-if00-port0";
      baudRate = 460800;
      flowControl = false;
    };
    # The unauthenticated REST API is only reachable by Home Assistant over WireGuard.
    rest.listenAddress = globals.wireguard.services-flat.hosts.${config.node.name}.ipv4;
  };

  systemd.services.otbr-agent = {
    wants = networkDependencies;
    after = networkDependencies;
  };

  hardware.bluetooth.enable = true;

  # The host radio is outside the Home Assistant container's network namespace.
  systemd.services.matter-ble-proxy = {
    description = "Bluetooth commissioning proxy for Matter.js";
    wantedBy = [ "multi-user.target" ];
    wants = [
      "bluetooth.service"
      "container@homeassistant.service"
      "systemd-networkd-wait-online@services-flat.service"
    ];
    after = [
      "bluetooth.service"
      "container@homeassistant.service"
      "systemd-networkd-wait-online@services-flat.service"
    ];
    serviceConfig = {
      ExecStart = "${lib.getExe' pkgs.python3Packages.matter-ble-proxy "matter-ble-proxy"} --server ws://${matterHost.ipv4}:5580/ble";
      DynamicUser = true;
      NoNewPrivileges = true;
      Restart = "always";
      RestartSec = "5s";
    };
  };

  globals.wireguard.services-flat.hosts.${config.node.name}.firewallRuleForNode = {
    patricknix-homeassistant.allowedTCPPorts = [ otbr.rest.listenPort ];
  };

  networking.nftables.firewall = {
    zones.thread.interfaces = [ otbr.interfaceName ];
    rules = {
      mdns = {
        from = [ "untrusted" ];
        to = [ "local" ];
        allowedUDPPorts = [ 5353 ];
      };
      thread-router-solicitation = {
        from = [ "untrusted" ];
        to = [ "local" ];
        extraLines = [ "ip6 hoplimit 255 icmpv6 type nd-router-solicit accept" ];
      };
      # Let the controller and commissioning phones reach Thread devices.
      # Replies are handled by conntrack.
      lan-to-thread = {
        from = [ "untrusted" ];
        to = [ "thread" ];
        extraLines = [ "meta nfproto ipv6 accept" ];
      };
    };
  };
}
