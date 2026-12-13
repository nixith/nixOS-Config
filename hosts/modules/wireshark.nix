{
  config,
  lib,
  ...
}:
let
  cfg = config.nixith.wireshark;
in
{

  options.nixith.wireshark = {
    enable = lib.mkEnableOption "enable wireshark (needs setuid :( )";
  };

  config = lib.mkIf cfg.enable {

    programs.wireshark = {
      enable = true;
      dumpcap.enable = true;
      usbmon.enable = true;
    };

    users.users.${config.nixith.user}.extraGroups = [ "wireshark" ];
  };
}
