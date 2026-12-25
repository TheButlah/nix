{
  config,
  lib,
  pkgs,
  username,
  mkDisableOption,
  ...
}:
let
  modname = "developer";
  # Shorter name to access final settings a
  # user of hello.nix module HAS ACTUALLY SET.
  # cfg is a typical convention.
  cfg = config.thebutlah."${modname}";

  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
  homeDirectory = if isDarwin then "/Users/${username}" else "/home/${username}";

  inherit (lib)
    mkIf
    mkEnableOption
    mkDefault
    ;

in
{
  options.thebutlah.${modname} = {
    enable = mkEnableOption "development tools";
    ai = mkDisableOption "AI tooling";
    android = mkDisableOption "Android Tooling";
    cs = mkDisableOption "C#";
    devops = mkDisableOption "DevOps";
    go = mkDisableOption "Golang";
    js = mkDisableOption "Javascript/Typescript";
    rust = mkDisableOption "Rust";
  };

  config = mkIf cfg.enable {
    home = {
      packages =
        with pkgs;
        [
          cmake
          zig
          gnumake
          ninja
          libiconv # see https://stackoverflow.com/a/69732679
          just

          git
          unstable.worktrunk
          gh

          python312

          picocom
          probe-rs-tools
          devcontainer

          taplo
          prettierd
        ]
        ++ lib.optionals cfg.go [
          go
        ]
        ++ lib.optionals cfg.android [
          android-tools
        ]
        ++ lib.optionals cfg.devops [
          awscli2
          cloudflare-warp
          cloudflared
          ngrok
          opentofu
          ssm-session-manager-plugin
        ]
        ++ lib.optionals cfg.ai [
          # AI
          unstable.claude-code
          unstable.codex
          unstable.mods
          unstable.ollama
          # unstable.ramalama
          unstable.whisper-cpp
          unstable.opencode
        ]
        ++ lib.optionals (cfg.ai && isLinux) [
          libnotify
        ]
        ++ lib.optionals cfg.rust [
          # Build tools
          cargo-binutils
          cargo-expand
          rustup
          unstable.cargo-zigbuild
        ]
        ++ lib.optionals cfg.js [
          fnm
          bun
        ];
    };

    home.file = {
      ".claude/settings.json" = mkIf cfg.ai {
        source = ../../xdg/claude.json;
      };
      ".codex/hooks.json" = mkIf (cfg.ai && isLinux) {
        source = ../../xdg/codex-hooks.json;
      };
    };

    home.sessionVariables = lib.attrsets.optionalAttrs cfg.ai {
      OPENCODE_ENABLE_EXA = mkIf cfg.ai "1";
    };

    home.shellAliases = mkIf cfg.ai {
      ocl = "ollama launch opencode --model";
    };

    xdg.enable = true;
    xdg.configFile = {
      "mods/mods.yml" = mkIf cfg.ai {
        source = ../../xdg/mods.yml;
      };
      "opencode/opencode.json" = mkIf cfg.ai {
        source = ../../xdg/opencode.json;
      };
      "worktrunk/config.toml" = {
        source = ../../xdg/worktrunk.toml;
      };
    };

    # shell stuff
    programs.zsh = {
      initContent = ''
        eval "$(wt config shell init zsh)"
      ''
      + (lib.optionalString cfg.js ''
        eval "$(fnm env --use-on-cd --shell zsh)"
        export BUN_INSTALL="$HOME/.bun"
        export PATH="$BUN_INSTALL/bin:$PATH"
      '')
      + (lib.optionalString cfg.cs ''
        export PATH="$PATH:${homeDirectory}/.dotnet/tools"
      '');
    };
  };
}
