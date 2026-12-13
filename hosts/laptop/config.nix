{
  config,
  pkgs,
  ...
}:
let
  pins = import ../../npins;

in
{

  nix.nixPath = [
    "nixos-system=${
      config.users.users.${config.nixith.user}.home
    }/nixos-config/hosts/laptop/system.nix:"
  ];
  imports = [
    "${pins.nixos-hardware}/framework/13-inch/12th-gen-intel/"
    ../modules/common.nix
    ../modules/iwd.nix
    ../modules/niri.nix
    ../modules/noctalia.nix
    ../modules/steam.nix
    ../modules/uefi.nix
    ../modules/wireshark.nix
    ./disko.nix
  ];

  nixith = {
    common = {
      enable = true;
      hostname = "laptop";
      facterReport = ./facter.json;
    };
    iwd.enable = true;
    niri.enable = true;
    noctalia.enable = true;
    steam.enable = true;
    uefi.enable = true;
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

  hardware = {
    brillo.enable = true; # brightness
    fw-fanctrl = {
      # framework fan stuff
      enable = true;
    };
    #disable, its' not needed
    framework.enableKmod = false;

  };

  system = {
    stateVersion = "26.05";
  };
}
