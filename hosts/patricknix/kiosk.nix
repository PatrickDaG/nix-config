{
  config,
  globals,
  lib,
  pkgs,
  ...
}:
let
  home = "/var/lib/kiosk";
  hassDomain = globals.services.homeassistant-patricknix.domain;
  hassUrl = "https://${hassDomain}";
  mealieUrl = "https://${globals.services.mealie.domain}/";
  nginx = globals.wireguard.users.hosts.patricknix-nginx;
  browser = pkgs.writeShellScript "kiosk-browser" ''
    # Let the VPN, reverse proxy and Home Assistant come up before opening the tabs.
    for _ in {1..20}; do
      if ${lib.getExe pkgs.curl} --fail --silent --max-time 2 ${lib.escapeShellArg hassUrl} >/dev/null; then
        break
      fi
      sleep 2
    done

    while true; do
      ${lib.getExe pkgs.chromium} --ozone-platform=wayland \
        --no-first-run --no-default-browser-check --disable-background-mode --start-maximized
      sleep 2
    done
  '';
  swaymsg = "${config.programs.sway.package}/bin/swaymsg";
  swayConfig = pkgs.writeText "kiosk-sway.conf" ''
    default_border none
    default_floating_border none
    xwayland disable
    seat * hide_cursor 1000
    input type:touch events enabled
    input type:keyboard xkb_layout ${config.services.xserver.xkb.layout}

    # Keep Chromium's tab strip for touch navigation in both directions.
    exec ${browser}
    exec ${lib.getExe pkgs.swayidle} -w timeout 300 '${swaymsg} "output * power off"' resume '${swaymsg} "output * power on"'
  '';
in
{
  globals.wireguard.users.hosts.${config.node.name} = { };
  networking.hosts.${nginx.ipv4} = [ hassDomain ];

  users.groups.kiosk = { };
  users.users.kiosk = {
    isSystemUser = true;
    group = "kiosk";
    inherit home;
    createHome = true;
  };
  # Keep browser logins across reboots without retaining the old desktop profile.
  environment.persistence."/persist".directories = [
    {
      directory = home;
      user = "kiosk";
      group = "kiosk";
      mode = "0700";
    }
  ];

  programs.chromium = {
    enable = true;
    extraOpts = {
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;
      BrowserSignin = 0;
      MetricsReportingEnabled = false;
      PasswordManagerEnabled = false;
      SearchSuggestEnabled = false;
      SyncDisabled = true;
      RestoreOnStartup = 4; # Open the configured URLs.
      RestoreOnStartupURLs = [
        "${hassUrl}/kiosk-home"
        mealieUrl
      ];
    };
  };
  programs.sway = {
    enable = true;
    xwayland.enable = false;
    extraPackages = [ ];
  };
  services.greetd = {
    enable = true;
    settings.default_session = {
      user = "kiosk";
      command = "${lib.getExe config.programs.sway.package} --config ${swayConfig}";
    };
  };
}
