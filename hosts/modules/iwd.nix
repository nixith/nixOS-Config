{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.nixith.iwd;
in
{

  options.nixith.iwd = {
    enable = lib.mkEnableOption "enable IWD for wireless management";
  };

  config = lib.mkIf cfg.enable {
    networking = {
      wireless.iwd = {
        enable = true;
        settings = {
          General = {
            ControlPortOverNL80211 = false;
            AddressRandomization = "network";
            #DisableANQP = false;
          };
        };
      };
      networkmanager.wifi.backend = "iwd";
    };
    boot.kernelModules = [ "pkcs8_key_parser" ];
    environment.systemPackages = with pkgs; [ impala ];
  };
}
