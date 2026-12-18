{ inputs, ... }:
{
  imports = [
    inputs.nixos-hardware.nixosModules.common-cpu-intel
    inputs.nixos-hardware.nixosModules.common-pc-laptop
    inputs.nixos-hardware.nixosModules.common-pc-laptop-ssd

    ../../config/basic

    # keep-sorted start
    ../../config/support/initrd-ssh.nix
    ../../config/support/physical.nix
    ../../config/support/secureboot.nix
    ../../config/support/zfs.nix
    # keep-sorted end

    ./fs.nix
    ./guests.nix
    ./kiosk.nix
    ./net.nix
    ./thread.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  topology.self.icon = "devices.laptop";

  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchDocked = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleSuspendKey = "ignore";
    HandleHibernateKey = "ignore";
  };
  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
  };
  services.tlp = {
    enable = true;
    settings = {
      # Keep Ethernet and the Zigbee and Thread radios available while idle.
      USB_AUTOSUSPEND = 0;
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";
    };
  };
}
