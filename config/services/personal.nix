{
  imports = [
    # port 80
    ./freshrss.nix
    ./firefly.nix
    # Apparently mongodb can only have one user at a time
    #./habitica.nix
    # port 3000
    ./yourspotify.nix
    # porte 3002
    ./mealie.nix
    # port 3003
    ./linkwarden.nix
    # Port 3004
    ./atuin.nix
    # Port 3005
    ./homebox.nix
  ];
}
