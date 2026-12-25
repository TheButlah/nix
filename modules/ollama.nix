{
  pkgs,
  config,
  lib,
  username,
  ...
}:
let
  modname = "ollama";
  cfg = config.thebutlah."${modname}";

  inherit (lib)
    mkIf
    mkEnableOption
    mkOption
    mkMerge
    ;
  mkDisableOption =
    name:
    mkOption {
      type = lib.types.bool;
      example = true;
      default = true;
      description = "Whether to enable ${name}.";
    };
  backends = {
    cpu = {
      package = pkgs.unstable.ollama;
    };
    vulkan = {
      package = pkgs.unstable.ollama-vulkan;
    };
    cuda = {
      package = pkgs.unstable.ollama-cuda;
    };
  };
  backend = backends.${cfg.backend};
in
{
  options.thebutlah.${modname} = {
    enable = mkEnableOption modname;
    backend = mkOption {
      type = lib.types.enum (lib.attrNames backends);
      description = "The ollama backend to use";
    };
    igpu = mkEnableOption "igpu";
  };

  config = mkIf cfg.enable {
    services.ollama = mkMerge [
      {
        enable = true;
        package = backend.package;
        environmentVariables = {
          OLLAMA_CONTEXT_LENGTH = "131072";
          OLLAMA_KV_CACHE_TYPE = "q8_0";
          OLLAMA_FLASH_ATTENTION = "1";
          OLLAMA_NUM_PARALLEL = "1";
          OLLAMA_MAX_LOADED_MODELS = "1";
        };
      }
      (mkIf cfg.igpu {
        environmentVariables.OLLAMA_IGPU_ENABLE = "1";
      })
    ];
    environment.sessionVariables.OLLAMA_HOST = config.services.ollama.host;
  };
}
