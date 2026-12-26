{
  pkgs,
  config,
  lib,
  username,
  ...
}:
let
  modname = "torrents";
  cfg = config.thebutlah."${modname}";

  inherit (lib)
    mkIf
    mkEnableOption
    ;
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
  };

  config = mkIf cfg.enable {
    # services.transmission = {
    #   enable = true;
    #   package = pkgs.transmission_4;
    # };
    environment.systemPackages = with pkgs; [
      transmission_4-qt
    ];
  };
}
