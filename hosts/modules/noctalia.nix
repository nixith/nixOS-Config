{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.nixith.noctalia;
in
{
  options.nixith.noctalia = {
    enable = lib.mkEnableOption "noctalia. It's a nice wayland shell";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      glib
    ];
    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      recommendedServices.enable = true;
    };

    services = {
      displayManager.noctalia-greeter = {
        enable = true;
        passwordlessSyncUsers = [ config.nixith.user ];
      };
      logind.settings.Login = {
        # this doesn't provide screen dimming,
        # but does work everywhere it's not inhibited
        # by another session manager
        IdleAction = "sleep";
        IdeActionSec = 560;
        HandleLidSwitch = "sleep"; # I beleive more flexible than "suspend"
        LidSwitchIgnoreInhibited = false; # I want inhibitors to work
        HoldoffTimeoutSec = "5s"; # 30s is absurd for this
      };
    };
  };

}
