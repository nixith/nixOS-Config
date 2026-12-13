{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.nixith.steam;
in
{

  options.nixith.steam = {
    enable = lib.mkEnableOption "Welcome to my gamer pad, tails";
  };

  config = lib.mkIf cfg.enable {

    programs.steam = {
      extraCompatPackages = with pkgs; [ proton-ge-bin ];
      package = pkgs.steam.override {
        extraLibraries =
          pkgs: with pkgs; [
            vulkan-tools
            bubblewrap
            mangohud
            gamemode
            libXcursor
            libXi
            libXinerama
            libXScrnSaver
            libpng
            pipewire
            libpulseaudio
            libvorbis
            stdenv.cc.cc.lib
            libkrb5
            keyutils
          ];
      };
      #extest.enable = true;
      enable = true;
      gamescopeSession = {
        enable = true;
        # env = gamescopeEnv;
        # args = gamescopeArgs;
      };
    };

    programs.gamemode = {
      enable = true;
      enableRenice = true;
      settings = {
        general = {
          renice = 10;
        };
      };
    };
  };
}
