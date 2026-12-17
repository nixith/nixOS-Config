{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.nixith.niri;

  pins = import ../../npins;
  niri-flake-repo = pins.niri;
  compat = import pins.flake-compat;

  niri = compat.load {
    src = niri-flake-repo;
  };
in
{

  options.nixith.niri = {
    enable = lib.mkEnableOption "enable niri, it's a nice WM";
  };

  config = lib.mkIf cfg.enable {
    nixpkgs.overlays =

      [
        niri.overlays.niri
      ];
    environment.systemPackages = [
      niri.packages.${pkgs.stdenv.hostPlatform.system}.xwayland-satellite-unstable
    ];
    programs.niri = {
      enable = true;
      package = pkgs.niri;
    };
    # use oo7-cli instead
    services.gnome.gnome-keyring.enable = pkgs.lib.mkForce false;
    xdg.portal.config.niri = {
      "org.freedesktop.impl.portal.Secret" = pkgs.lib.mkForce "oo7-portal";
    };

  };
}
