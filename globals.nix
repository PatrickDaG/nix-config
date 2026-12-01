{
  config,
  lib,
  inputs,
  ...
}:
let
  inherit (config) globals;
  extraBuiltins = import ./nix/extra-builtins.nix;
  rageImportEncrypted =
    assert lib.assertMsg (builtins ? exec)
      "builtins.exec is not available, so repo.secrets cannot be decrypted. Did you forget to set `allow-unsafe-native-code-during-evaluation = true` ?";
    extraBuiltins.rageImportEncrypted;
in
{
  imports = [
    (rageImportEncrypted inputs.self.secretsConfig.masterIdentities ./secrets/global.nix.age)
  ];
  globals = {
    net.vlans = {
      house = {
        cidrv4 = "10.99.30.0/24";
        cidrv6 = "fd30::/64";
      };
    };
    services = {
      adguardhome = {
        domain = "adguardhome.${globals.domains.web}";
        ip = 10;
      };
      forgejo = {
        domain = "forge.${globals.domains.web}";
        ip = 13;
      };
      immich = {
        domain = "immich.${globals.domains.web}";
      };
      nextcloud = {
        domain = "nc.${globals.domains.web}";
      };
      ollama = {
        domain = "ai.${globals.domains.web}";
      };
      paperless = {
        domain = "ppl.${globals.domains.web}";
      };
      fritz = {
        domain = "fritz.${globals.domains.web}";
      };
      freshrss = {
        domain = "rss.${globals.domains.web}";
      };
      vaultwarden = {
        domain = "pw.${globals.domains.web}";
      };
      yourspotify = {
        domain = "sptfy.${globals.domains.web}";
      };
      apispotify = {
        domain = "apisptfy.${globals.domains.web}";
      };
      kanidm = {
        domain = "auth.${globals.domains.web}";
      };
      oauth2-proxy = {
        domain = "oauth2.${globals.domains.web}";
      };
      actual = {
        domain = "actual.${globals.domains.web}";
      };
      firefly = {
        domain = "money.${globals.domains.web}";
      };
      firefly-data-importer = {
        domain = "ff-import.${globals.domains.web}";
      };
      homebox = {
        domain = "homebox.${globals.domains.web}";
      };
      invidious = {
        domain = "yt.${globals.domains.web}";
      };
      blog = {
        domain = "blog.${globals.domains.web}";
      };
      netbird = {
        domain = "netbird.${globals.domains.web}";
        ip = 16;
      };
      grafana = {
        domain = "grafana.${globals.domains.web}";
      };
      loki = {
        domain = "loki.${globals.domains.web}";
      };
      influxdb = {
        domain = "influxdb.${globals.domains.web}";
      };
      nginx = {
        domain = globals.domains.web;
        ip = 6;
      };
      samba = {
        domain = "smb.${globals.domains.web}";
        ip = 12;
      };
      ddclient = {
      };
      teamspeak = {
        domain = "ts.${globals.domains.web}";
        ip = 9;
      };
      homeassistant = {
        domain = "hs.${globals.domains.web}";
      };
      homeassistant-patricknix = {
        domain = "ha.${globals.domains.web}";
      };
      zigbee2mqtt-patricknix = {
        domain = "zig.${globals.domains.web}";
      };
      esphome-patricknix = {
        domain = "esph.${globals.domains.web}";
      };
      esphome = {
        domain = "esp.${globals.domains.web}";
      };
      idmail = {
        domain = "alias.${globals.domains.mail_public}";
      };
      jellyfin = {
        domain = "jellyfin.${globals.domains.web}";
      };
      headscale = {
        domain = "scale.${globals.domains.web}";
        ip = 17;
      };
      firezone = {
        host = "torweg";
        domain = "fz.${globals.domains.web}";
      };
      linkwarden = {
        domain = "lw.${globals.domains.web}";
      };
      elisabeth = {
        domain = "home.${globals.domains.web}";
        ip = 2;
      };
      mealie = {
        domain = "mealie.${globals.domains.web}";
      };
      atuin = {
        domain = "atuin.${globals.domains.web}";
      };
      habitica = {
        domain = "habits.${globals.domains.web}";
      };
    };
  };
}
