{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.nixith.common;
  pins = import ../../npins;
in
{

  imports = [
    "${pins.disko}/module.nix"
    "${pins.home-manager}/nixos"
    "${pins.nix-index-database}/nixos-module.nix"
    ./networkd.nix
    ./run0.nix
    ./tailscale.nix
  ];

  options.nixith = {
    user = lib.mkOption {
      default = "alice";
      type = lib.types.str;
    };
    common = {
      enable = lib.mkEnableOption "enable common options across all systems";
      hostname = lib.mkOption {
        type = lib.types.str;
      };

      facterReport = lib.mkOption {
        type = lib.types.path;
      };
    };
  };

  config = lib.mkIf cfg.enable {

    #hardware config
    hardware.facter.reportPath = cfg.facterReport;

    # nixos stuff
    system = {
      # use etc overlay
      etc.overlay.enable = true;
      # and nixos-init
      nixos-init.enable = true;
    };

    #nix (the lang/daemon) config stuff & utilities
    nixpkgs = {
      config.allowUnfree = true;
      overlays = [
        (import (pins.nixivim)).overlays.default
        (final: prev: {
          inherit (prev.lixPackageSets.stable)
            nixpkgs-review
            nix-eval-jobs
            nix-fast-build
            colmena
            ;
        })
      ];
    };

    nix = {
      package = pkgs.lixPackageSets.stable.lix;

      registry.nixpkgs.to = {
        type = "path";
        path = pins.nixpkgs;
      };

      channel.enable = false;

      nixPath = [ "nixpkgs=${pins.nixpkgs}" ];

      settings = {
        substituters = [
          "https://cache.nixos.org/"
          "https://cuda-maintainers.cachix.org"
          "https://hydra.nixos.org/"
          "https://niri-epireyn.cachix.org"
          "https://nix-community.cachix.org"
        ];
        trusted-public-keys = [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "cuda-maintainers.cachix.org-1:0dq3bujKpuEPMCX6U4WylrUDZ9JyUG0VpVZa7CNfq5E="
          "hydra.nixos.org-1:CNHJZBh9K4tP3EKF6FkkgeVYsS3ohTl+oS0Qa8bezVs="
          "niri-epireyn.cachix.org-1:tlVyFN7CtsDT+ZcLPS+ekFWeT1X6X4OqvWqbBMyIzFA="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ];

        auto-optimise-store = true; # Optimise syslinks
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        trusted-users = [
          "root"
          "@wheel"
        ];
      };
    };

    # nh
    ### services

    #networking
    services.firewalld.enable = true;
    networking.nftables.enable = true;
    nixith.networkd.enable = true;

    #systemd
    systemd.package = config.boot.kernelPackages.systemd;

    #general
    nixith.tailscale.enable = true;
    services = {
      bootvine.enable = true; # pretty bootup
      flatpak.enable = true; # flatpak!!
      fwupd.enable = true; # firmware updates
      oo7.enable = true; # keyring
      printing.enable = true; # CUPS.
      udev.enable = true; # hardware rules.
      udisks2.enable = true; # auto-mount disks
      upki.enable = true; # modern cert management
      userborn.enable = true; # nonscript user management
      upower.enable = true; # manages power

      avahi = {
        enable = true;
        openFirewall = true;
      };

      dbus = {
        # dbus unfortunately. Varlink NOW!
        enable = true;
        apparmor = "enabled";
      };

      kmscon = {
        # make the vt look nice
        enable = true;
        hwRender = true;
        # fonts = [
        #   {
        #     name = "Lilex Nerd Font Regular";
        #     package = pkgs.nerdfonts.override { fonts = [ "Lilex" ]; };
        #   }
        # ];
        # config = "font-size=14";
        extraOptions = "--term xterm-256color";
      };

      pipewire = {
        # sound, but also other things
        enable = true;
        alsa.enable = true;
      };

    };

    # portals!!
    xdg = {
      icons.enable = true;
      portal = {
        enable = true;
      };
    };

    # virtualisations
    virtualisation = {
      qemu = {
        firmware.enable = true;
      };
      podman = {
        enable = true;
        dockerCompat = true;
        dockerSocket.enable = true;
        autoPrune = {
          enable = true;
        };
        defaultNetwork.settings.dns_enabled = true;
      };
      containers = {
        ociSeccompBpfHook.enable = true;
      };
    };

    ### programs
    nixith.run0.enable = true;
    programs = {
      fish.enable = true; # nice shell
      nix-index-database.comma.enable = true;
      command-not-found.enable = false;

      nh = {
        # nice nixos interface
        enable = true;
        clean.enable = true;
        clean.extraArgs = "--keep 5 --keep-since 5d";
      };

      nix-ld = {
        # run regular binaries
        enable = true;
        libraries = with pkgs; [
          (pkgs.runCommand "steamrun-lib" { } "mkdir $out; ln -s ${pkgs.steam-run.fhsenv}/usr/lib64 $out/lib")
        ];
      };

      vellum = {
        # draw on the screen
        enable = true;
        settings = {
          clear_on_escape = true;
        };
      };

      kdeconnect.enable = true; # pair phone with 'puter
    };

    ### common system utilities

    #generally available things
    environment = {
      systemPackages = with pkgs; [
        git
        jujutsu
        nh
        npins
        (lib.hiPrio (
          # see nix-ld section
          writeShellScriptBin "python3"
            ''LD_LIBRARY_PATH=$NIX_LD_LIBRARY_PATH exec -a $0 ${python3}/bin/python3 "$@"''
        ))
      ];
      # for home-manager xdg portals
      pathsToLink = [
        "/share/xdg-desktop-portal"
        "/share/applications"
      ];
    };

    #Localization
    time.timeZone = "America/New_York";
    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };

    #fonts
    fonts = {
      enableDefaultPackages = true;
      packages =
        with pkgs;
        [
          julia-mono
          corefonts
        ]
        ++ (with pkgs.nerd-fonts; [
          fira-code
          jetbrains-mono
          iosevka
          comic-shanns-mono
          lilex
        ]);
    };

    # power
    powerManagement = {
      enable = true;
      powertop.enable = true;
      cpuFreqGovernor = "ondemand";
    };

    # early boot options
    boot = {
      zswap.enable = true; # performance/stability
      binfmt = {
        # run aarch64 stuff
        emulatedSystems = [ "aarch64-linux" ];
        preferStaticEmulators = true;
        registrations.aarch64-linux.fixBinary = true;
      };
      kernelPackages = pkgs.linuxPackages_latest;
      loader = lib.mkIf (!config.boot.isContainer) {
        efi = {
          canTouchEfiVariables = true;
          efiSysMountPoint = "/boot/";
        };
        grub.enable = lib.mkForce false; # not a fan of grub
        systemd-boot = {
          enable = true;
          bootCounting.enable = true;
        };
      };
    };

    # security
    security = {
      apparmor.enable = true;
      tpm2.enable = true;
      rtkit.enable = true;
      polkit.enable = true;
    };
    hardware.enableRedistributableFirmware = true;

    # Machine name
    networking.hostName = cfg.hostname;

    ### enable the user
    users.users.${config.nixith.user} = {
      isNormalUser = true;
      uid = 1000;
      description = "Me!";
      extraGroups = [
        "audio"
        "dialout"
        "fuse"
        "plugdev"
        "podman"
        "printer"
        "video"
        "wheel"
      ];
      shell = config.programs.fish.package;
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPLMtBjXvadChqa2pZIvJ6eHrkcYD87/skfl3Kjwg6dO alice@nixos"
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIIPaVl79+s2dP8W0RbBNSaCnnpKey0FIYbZ87/AE4vSeAAAABHNzaDo= alice@ykey"
      ];
      initialPassword = "changeme!";
    };

  };

}
