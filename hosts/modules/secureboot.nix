{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.nixith.secureboot;

  pins = import ../../npins;
  lanzaboote = import pins.lanzaboote { inherit pkgs; };
in
{

  imports = [ lanzaboote.nixosModules.lanzaboote ];

  options.nixith.secureboot = {
    enable = lib.mkEnableOption "enable secure boot";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      # For debugging and troubleshooting Secure Boot.
      pkgs.sbctl
    ];

    # Lanzaboote currently replaces the systemd-boot module.
    # This setting is usually set to true in configuration.nix
    # generated at installation time. So we force it to false
    # for now.
    boot.loader.systemd-boot.enable = lib.mkForce false;

    boot.lanzaboote = {
      enable = true;
      autoGenerateKeys.enable = true;
      autoEnrollKeys = {
        enable = true;
        includeFirmwareBuiltinKeys = true;
        autoReboot = true;
      };
      pkiBundle = "/var/lib/sbctl";
    };
  };
}
