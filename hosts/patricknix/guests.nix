{
  config,
  inputs,
  lib,
  minimal,
  ...
}:
let
  guestNames = [
    "homeassistant"
    "esphome"
    "nginx"
    "mosquitto"
    "zigbee2mqtt"
  ];
in
{
  guests = lib.genAttrs guestNames (guestName: {
    backend = "container";
    autostart = true;
    # Siblings of the host's lan-house macvlan can reach its WireGuard endpoint.
    container.macvlans = [ "lan01:mv-house" ];
    zfs = {
      "/state" = {
        pool = "rpool";
        dataset = "local/guests/${guestName}";
      };
      "/persist" = {
        pool = "rpool";
        dataset = "safe/guests/${guestName}";
      };
    };
    extraSpecialArgs = {
      inherit (inputs.self) nodes globals;
      inherit (inputs.self.pkgs.x86_64-linux) lib;
      inherit inputs minimal;
    };
    modules = [
      ../../config/basic
      ./${guestName}.nix
      inputs.microvm.nixosModules.microvm-options
      {
        node.secretsDir = config.node.secretsDir + "/${guestName}";
        networking.nftables.firewall.zones.untrusted.interfaces = [ "mv-house" ];
        systemd.network.networks."10-mv-house" = lib.mkIf (guestName == "nginx") {
          DHCP = lib.mkForce "no";
          address = [
            "192.168.178.6/24"
            "fd7a:3539:5f0e:0::6/64"
          ];
          gateway = [
            "192.168.178.1"
            "fd7a:3539:5f0e:0::1"
          ];
        };
      }
    ];
  });

  # Match this dongle by serial so other USB serial devices cannot replace it.
  services.udev.extraRules = ''
    SUBSYSTEM=="tty", ATTRS{idVendor}=="10c4", ATTRS{idProduct}=="ea60", ATTRS{serial}=="d86f998a81f3ef119046bf1b6d9880ab", SYMLINK+="zigbee", GROUP="dialout", MODE="0660", TAG+="systemd", ENV{SYSTEMD_ALIAS}+="/dev/zigbee"
  '';

  containers.zigbee2mqtt = {
    extraFlags = [ "--bind=/dev/zigbee:/dev/zigbee" ];
    allowedDevices = [
      {
        modifier = "rw";
        node = "/dev/zigbee";
      }
    ];
  };

  # The host can use a USB Ethernet adapter, so wait for udev to name the parent link.
  systemd.services = lib.genAttrs (map (name: "container@${name}") guestNames) (
    unit:
    let
      devices = [
        "sys-subsystem-net-devices-lan01.device"
      ]
      ++ lib.optional (unit == "container@zigbee2mqtt") "dev-zigbee.device";
    in
    {
      requires = devices;
      after = devices;
    }
  );
}
