{
  config,
  pkgs,
  lib,
  ...
}:
let
  pins = import ../../npins;
in
{

  nix.nixPath = [
    "nixos-system=${config.users.users.${config.nixith.user}.home}/nixos-config/hosts/wsl/system.nix:"
  ];
  imports = [
    ../modules/common.nix
    (import pins.NixOS-WSL).outputs.nixosModules.default
  ];

  nixith = {
    common = {
      enable = true;
      hostname = "worktop";
      facterReport = ./facter.json;
    };
    run0.enable = lib.mkForce false; # doesn't work on WSL. No PAM session.
    tailscale.enable = lib.mkForce false; # for obvious reasons
  };

  wsl = {
    enable = true;
    interop.register = true;
    useWindowsDriver = true;
    defaultUser = "alice";
  };

  home-manager = {
    backupFileExtension = "backup";
    useGlobalPkgs = true;
    users.${config.nixith.user} = import ../modules/home.nix {
      user = config.nixith.user;
      gui = false;
      inherit
        pkgs
        ;
    };
  };

  system = {
    stateVersion = "26.11";
  };
}
