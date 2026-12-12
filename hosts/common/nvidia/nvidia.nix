{ config, pkgs, ... }:
{
  #boot.kernelParams = [ "nvidia.NVreg_PreserveVideoMemory" ];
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

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
  };
}
