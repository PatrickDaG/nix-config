{
  inputs,
  ...
}:
{
  imports = [
    ../../modules-hm/persistence-disabled.nix

    inputs.nix-index-database.homeModules.nix-index
    inputs.nixvim.homeModules.nixvim
    inputs.omp.homeManagerModules.default

    ./shared.nix
  ];

  home = {
    username = "patrick";
    homeDirectory = "/home/patrick";
    stateVersion = "24.05";
  };

  programs.home-manager.enable = true;
  targets.genericLinux.enable = true;
  systemd.user.startServices = "sd-switch";
}
