{
  pkgs,
  config,
  lib,
  username,
  hostname,
  ...
}:
let
  inherit (pkgs.stdenv) isDarwin;
  inherit (pkgs.stdenv) isLinux;
in
{

  imports = [
    ../../modules/hm/common.nix
  ];

  home.packages = with pkgs; [
    nixgl.nixGLIntel
    nixgl.nixVulkanIntel
    unityhub
  ];

  programs.git.settings.user = {
    name = "Ryan Butler";
    email = "thebutlah" + "@" + "gmail.com";
  };

  thebutlah = {
    _1password.enable = true;
    developer.enable = true;
    music.enable = true;
    social.enable = true;
    terminal = {
      enable = true;
      nvim = true;
    };
    wayland.enable = isLinux;
    eda.enable = true;
  };

  programs.ssh.settings =
    let
      defaultSsh = ../../ssh-keys/1password.pub;
    in
    {
      "*" = {
        IdentityAgent = "~/.1password/agent.sock";
        IdentityFile = "${defaultSsh}";
        IdentitiesOnly = true;
      };
      "gh" = {
        Hostname = "github.com";
        User = "git";
        IdentityFile = "${defaultSsh}";
      };
    };
}
