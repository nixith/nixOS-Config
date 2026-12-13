{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.nixith.nvidia;
in
{

  options.nixith.nvidia = {
    enable = lib.mkEnableOption "setup nvidia hardware things";
  };

  config = lib.mkIf cfg.enable {
    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.graphics = {
      extraPackages = with pkgs; [
        nvidia-vaapi-driver
        libvdpau-va-gl
      ];
    };

    hardware.nvidia-container-toolkit.enable = true;
    hardware.nvidia = {
      open = true;
      modesetting.enable = true;
      powerManagement.enable = true;
    };

    environment.variables.LIBVA_DRIVER_NAME = "nvidia";
  };
}
