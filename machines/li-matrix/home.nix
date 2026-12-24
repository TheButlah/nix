{
  pkgs,
  config,
  lib,
  username,
  hostname,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
in
{

  imports = [
    ../../modules/hm/common.nix
  ];

  # thebutlah.terminal = {
  #   enable = true;
  #   nvim = true;
  # };

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "24.11";
}
