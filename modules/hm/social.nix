{
  pkgs,
  config,
  lib,
  username,
  mkDisableOption,
  system,
  ...
}:
let
  modname = "social";
  # Shorter name to access final settings a
  # user of hello.nix module HAS ACTUALLY SET.
  # cfg is a typical convention.
  cfg = config.thebutlah."${modname}";

  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
  homeDirectory = if isDarwin then "/Users/${username}" else "/home/${username}";

  inherit (lib)
    mkIf
    mkEnableOption
    ;
in
{
  options.thebutlah.${modname} = {
    enable = mkEnableOption "social apps";
    discord = mkDisableOption "discord";
  };

  config = mkIf cfg.enable {
    home.packages =
      with pkgs;
      lib.optionals cfg.discord [
        unstable.legcord
      ];
  };
}
