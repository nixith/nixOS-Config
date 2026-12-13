{
  config,
  lib,
  ...
}:
let
  cfg = config.nixith.tailscale;
in
{

  options.nixith.tailscale = {
    enable = lib.mkEnableOption "enable tailscale with configs";
  };

  config = lib.mkIf cfg.enable {

    services = {
      tailscale = {
        useRoutingFeatures = "both";
        openFirewall = true;
        enable = true;
      };
    };

    systemd.services.tailscaled.serviceConfig.Environment = lib.mkIf config.networking.nftables.enable [
      "TS_DEBUG_FIREWALL_MODE=nftables"
    ];
    networking.firewall = {
      enable = true;
      trustedInterfaces = [ "tailscale0" ];
      allowedUDPPorts = [ config.services.tailscale.port ];
    };
  };
}
