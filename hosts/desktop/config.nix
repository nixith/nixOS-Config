{
  config,
  pkgs,
  ...
}:
{

  nix.nixPath = [
    "nixos-system=${
      config.users.users.${config.nixith.user}.home
    }/nixos-config/hosts/desktop/system.nix:"
  ];
  imports = [
    ../modules/common.nix
    ../modules/iwd.nix
    ../modules/niri.nix
    ../modules/noctalia.nix
    ../modules/nvidia.nix
    ../modules/steam.nix
    ../modules/wireshark.nix
    ../modules/secureboot.nix
    ./disko.nix
  ];

  nixith = {
    common = {
      enable = true;
      hostname = "tapeti";
      facterReport = ./facter.json;
    };
    niri.enable = true;
    noctalia.enable = true;
    nvidia.enable = true;
    secureboot.enable = true;
    steam.enable = true;
    wireshark.enable = true;
  };

  home-manager = {
    backupFileExtension = "backup";
    useGlobalPkgs = true;
    users.${config.nixith.user} = import ../modules/home.nix {
      user = config.nixith.user;
      inherit
        pkgs
        ;
    };
  };

  systemd.network = {
    networks."lan" = {
      matchConfig.Name = "enp0s31f6";
      DHCP = "yes";
      networkConfig = {
        Description = "Ethernet";
        IPv6AcceptRA = "yes";
        DHCP = "yes";
        #LLDP = "yes";
        #EmitLLDP = "customer-bridge";
      };
    };
  };

  system = {
    stateVersion = "26.11";
  };
}
