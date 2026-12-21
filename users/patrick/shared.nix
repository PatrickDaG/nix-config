{ pkgs, ... }:
{
  imports = [
    ./alias.nix
    ./ssh.nix
    ./programs/claude.nix
    ./programs/codex.nix
    ./programs/direnv.nix
    ./programs/gdb.nix
    ./programs/git
    ./programs/htop.nix
    ./programs/nix.nix
    ./programs/nvim
    ./programs/pager.nix
    ./programs/pi.nix
    ./programs/zsh
  ];

  home.packages = with pkgs; [
    gh
    nixpkgs-review
  ];
}
