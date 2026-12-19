{
  config,
  lib,
  globals,
  ...
}:
let
  houseParent = {
    # The physical link is only a parent for macvlan interfaces.
    networkConfig = {
      DHCP = "no";
      IPv6AcceptRA = false;
      LinkLocalAddressing = "no";
    };
    linkConfig.RequiredForOnline = "carrier";
    extraConfig = ''
      [Network]
      MACVLAN=lan-house
    '';
  };
in
{
  networking.hostId = config.secrets.secrets.local.networking.hostId;

  boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

  systemd.network.netdevs = {
    "50-macvlan-house" = {
      netdevConfig = {
        Name = "lan-house";
        Kind = "macvlan";
      };
      extraConfig = ''
        [MACVLAN]
        Mode=bridge
      '';
    };
  };
  systemd.network.networks = {
    "10-lan-house" = houseParent // {
      matchConfig.Name = "lan01";
    };
    "20-lan-house" = {
      matchConfig.Name = "lan-house";
      networkConfig = {
        IPv6PrivacyExtensions = "yes";
        DHCP = "no";
      };
      dhcpV6Config.UseDNS = false;
      gateway = [
        (lib.net.cidr.host 1 "192.168.178.0/24")
        (lib.net.cidr.host 1 "fd7a:3539:5f0e:0::/64")
      ];
      address = [
        (lib.net.cidr.hostCidr 2 "192.168.178.0/24")
        (lib.net.cidr.hostCidr 2 "fd7a:3539:5f0e:0::/64")
      ];
    };
  };
  networking.nftables.firewall.zones.untrusted.interfaces = [ "lan-house" ];
  networking.nftables.firewall.rules = {
    wireguard-services-flat = {
      from = [ "untrusted" ];
      to = [ "local" ];
      allowedUDPPorts = [ globals.wireguard.services-flat.port ];
    };
    # Relay only between participants of this network, never other networks.
    forward-services-flat-wireguard = {
      from = [ "wg-services-flat" ];
      to = [ "wg-services-flat" ];
      verdict = "accept";
    };
  };
  globals.wireguard.services-flat = {
    host = lib.net.cidr.host 2 "192.168.178.0/24";
    cidrv4 = "10.46.0.0/20";
    cidrv6 = "fd00:1768::/112";
    port = 51824;
    idFile = ../../ids.json;
    hosts.${config.node.name} = {
      # Keep the former relay address without changing patricknix's ID in other networks.
      id = lib.mkForce 100;
      server = true;
    };
  };

  boot.initrd = {
    kernelModules = [ "macvlan" ];
    availableKernelModules = [
      "8021q"
      "cdc_ncm" # ASIX AX88179 USB Ethernet in CDC-NCM mode
      "r8152" # Realtek RTL8153 USB Ethernet
    ];
    systemd.network = {
      enable = true;
      # Keep LAN addresses off the parent so no connected routes leak into stage 2.
      netdevs = { inherit (config.systemd.network.netdevs) "50-macvlan-house"; };
      networks = {
        "10-lan-house" = houseParent // {
          matchConfig.MACAddress = config.secrets.secrets.local.networking.interfaces.lan01.mac;
        };
        inherit (config.systemd.network.networks) "20-lan-house";
      };
    };
  };
}
