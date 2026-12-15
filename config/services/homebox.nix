{
  config,
  globals,
  nodes,
  ...
}:
let
  port = 3005;
in
{
  globals.services.homebox.host = config.node.name;
  globals.wireguard.services.hosts.${config.node.name}.firewallRuleForNode.elisabeth-nginx.allowedTCPPorts =
    [ port ];

  age.secrets.homebox-oauth2-client-secret = {
    inherit (nodes.${globals.services.kanidm.host}.config.age.secrets.oauth2-homebox) rekeyFile;
  };

  services.homebox = {
    enable = true;
    secrets.HBOX_OIDC_CLIENT_SECRET = config.age.secrets.homebox-oauth2-client-secret.path;
    settings = {
      HBOX_WEB_PORT = toString port;
      HBOX_OPTIONS_ALLOW_REGISTRATION = "false";
      HBOX_OPTIONS_ALLOW_LOCAL_LOGIN = "false";
      HBOX_OPTIONS_TRUST_PROXY = "true";

      HBOX_OIDC_ENABLED = "true";
      HBOX_OIDC_AUTO_REDIRECT = "true";
      HBOX_OIDC_CLIENT_ID = "homebox";
      HBOX_OIDC_ISSUER_URL = "https://${globals.services.kanidm.domain}/oauth2/openid/homebox";
      HBOX_OIDC_SCOPE = "openid email profile groups";
      HBOX_OIDC_ALLOWED_GROUPS = "homebox.access@${globals.services.kanidm.domain}";
      HBOX_OIDC_VERIFY_EMAIL = "true";
    };
  };

  environment.persistence."/persist".directories = [
    {
      directory = "/var/lib/homebox";
      user = "homebox";
      group = "homebox";
      mode = "750";
    }
  ];
}
