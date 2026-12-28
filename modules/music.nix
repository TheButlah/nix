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
  configDir = "${config.users.users.ryan.home}/.config";
  syncConfigDir = "${configDir}/bandcampsync";
  cookieFile = "${syncConfigDir}/cookies.txt";
  musicDir = "${config.services.navidrome.settings.MusicFolder}";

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

      users.groups = {
        music = { };
        bandcampsync = { };
      };
      users.users."${username}".extraGroups = [ "music" ];

      users.users.bandcampsync = {
        isSystemUser = true;
        group = "bandcampsync";
      };

      services.navidrome = {
        enable = true;
        openFirewall = false;

        settings = {
          Address = "0.0.0.0";
          Port = 4533;
          MusicFolder = "/srv/music";
        };
      };
      systemd.services.navidrome.serviceConfig = {
        SupplementaryGroups = [ "music" ];
        ReadOnlyPaths = [ "${musicDir}" ];
      };

      networking.firewall.interfaces.tailscale0.allowedTCPPorts = [
        config.services.navidrome.settings.Port
      ];

      systemd.tmpfiles.settings.navidromeDirs = {
        "${musicDir}" = {
          d = {
            user = lib.mkForce "${username}";
            group = lib.mkForce "music";
            mode = lib.mkForce "2770";
          };

          Z = {
            group = "music";
            mode = "~2770"; # tilde ensures only dirs get setgid/execute
          };
        };
      };

      systemd.tmpfiles.settings.bandcampsync = {
        "${syncConfigDir}".d = {
          user = "ryan";
          group = "bandcampsync";
          mode = "2750";
        };

        "${cookieFile}".z = {
          user = "ryan";
          group = "bandcampsync";
          mode = "0640";
        };
      };

      systemd.services.bandcampsync = {
        description = "Synchronize Bandcamp purchases";

        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];

        unitConfig = {
          ConditionFileNotEmpty = cookieFile;
          RequiresMountsFor = musicDir;
        };

        serviceConfig = {
          Type = "oneshot";
          User = "bandcampsync";
          Group = "bandcampsync";
          SupplementaryGroups = [ "music" ];
          UMask = "0007";

          ExecStart = "${pkgs.bandcampsync}/bin/bandcampsync --cookies /run/bandcampsync-config/cookies.txt --directory ${musicDir}";

          ProtectSystem = "strict";
          ProtectHome = "tmpfs";
          BindReadOnlyPaths = [
            "${syncConfigDir}:/run/bandcampsync-config"
          ];
          ReadWritePaths = [ musicDir ];
          PrivateTmp = true;
          NoNewPrivileges = true;
        };
      };

      systemd.paths.bandcampsync = {
        wantedBy = [ "paths.target" ];
        pathConfig.PathChanged = cookieFile;
      };

      systemd.timers.bandcampsync = {
        wantedBy = [ "timers.target" ];

        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
        };
      };

    })
  ]);
}
