{
  pkgs,
  config,
  lib,
  hostname,
  username,
  hostSystem,
  ...
}:
let
  modname = "music";
  system = pkgs.stdenv.hostPlatform.system;
  # Shorter name to access final settings a
  # user of hello.nix module HAS ACTUALLY SET.
  # cfg is a typical convention.
  cfg = config.thebutlah."${modname}";

  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
  homeDirectory = if isDarwin then "/Users/${username}" else "/home/${username}";

  inherit (lib)
    mkIf
    mkMerge
    mkEnableOption
    ;
in
{
  options.thebutlah.${modname} = {
    enable = mkEnableOption "music apps";
    mixxx = mkEnableOption "mixxx";
    navidrome = mkEnableOption "navidrome";
  };

  config = mkIf cfg.enable (mkMerge [
    {
      environment.systemPackages =
        with pkgs;
        lib.optionals cfg.mixxx [
          mixxx
        ]
        ++ lib.optionals (system == "x86_64-linux") [
          spotify
        ]
        ++ [
          feishin
        ];

      # services.spotifyd = {
      #   enable = (system == "aarch64-linux");
      #   settings.global = {
      #     backend = "pulseaudio";
      #     # device_name = hostname;
      #     # device_type = "computer";
      #     disable_discovery = false;
      #     zeroconf_port = 57621;
      #   };
      # };
    }
    (mkIf cfg.navidrome {
      services.navidrome = {
        enable = true;
        openFirewall = false;

        settings = {
          Address = "0.0.0.0";
          Port = 4533;
          MusicFolder = "/srv/music";
        };
      };

      networking.firewall.interfaces.tailscale0.allowedTCPPorts = [
        config.services.navidrome.settings.Port
      ];

      systemd.tmpfiles.settings.navidromeDirs."${config.services.navidrome.settings.MusicFolder}".d = {
        mode = lib.mkForce "2750";
        user = lib.mkForce username;
        group = lib.mkForce "navidrome";
      };
    })
  ]);
}
