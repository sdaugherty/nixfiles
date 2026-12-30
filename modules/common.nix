{ config, pkgs, lib, inputs, ... }:

let
  sshAuthorizedKeys = [
    ''ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPmTkcqfVI29TNfSaLBs0sY37bF9GrXAuPN00C6zti/K stephanie@mystra''
    ''ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDqfv884JKbj4mt4n6lmqqzCFiZ08oV2vfXfOUCtviU7 stephanie@sune''
  ];
in
{
  imports = [
    inputs.nix-index-database.nixosModules.nix-index
    ./apps_cli.nix
    ./apps_desktop.nix
    ./dev_cli.nix
    ./dev_desktop.nix
    ./gaming_desktop.nix
    ./emulators_desktop.nix
    ./kde_desktop.nix
    ./niri_desktop.nix
    ./cinnamon_desktop.nix
    ./nvidia_desktop.nix
    ./amd_desktop.nix
    ./grocy_cli.nix
    ./wireguard_cli.nix
    ./watercooling_desktop.nix
    ./input_remapper_desktop.nix
    ./opendeck_desktop.nix
    ./pin_auth_desktop.nix
  ];

  options.myConfig.modules = {
    common_cli.enable = lib.mkEnableOption "Common CLI services and applications";
    common_desktop.enable = lib.mkEnableOption "Common desktop services and applications";
  };



  config = lib.mkMerge [
    (lib.mkIf config.myConfig.modules.common_cli.enable {
      # nix-index configuration (package defaults to nix-index-with-db via nix-index-database)
      programs.nix-index.enable = true;
      programs.nix-index-database.comma.enable = true;

      # Bootloader.
      boot.loader.systemd-boot.enable = lib.mkDefault true;
      boot.loader.efi.canTouchEfiVariables = lib.mkDefault true;

      # Kernel pinned independently via nixpkgs-kernel flake input — update that input to change the kernel.
      # Temporarily pinned to linuxPackages_7_3 (7.3.x) instead of linuxPackages_latest (7.4.0) to avoid an
      # amdgpu DCN 4.0.1 phantom-plane NULL pointer dereference in dml21_program_dc_pipe (drm/amd #6307/#6327).
      # Switch back to linuxPackages_latest once 7.4.1+ with the fix is available.
      boot.kernelPackages =
        (inputs.nixpkgs-kernel.legacyPackages.${pkgs.stdenv.hostPlatform.system}.linuxPackages_7_3).extend (
          final: prev: {
            # openrazer 3.12.3's kernel driver calls strncpy(), which Linux 7.2
            # removed outright (not just the header — the symbol is gone).
            # Upstream fixed this in 3.12.4 by switching to strscpy(); nixpkgs
            # still pins 3.12.3, so pull the fixed release directly.
            # Drop this override once nixpkgs bumps past 3.12.3.
            openrazer = prev.openrazer.overrideAttrs (old: {
              version = "3.12.4-${prev.kernel.version}";
              src = pkgs.fetchFromGitHub {
                owner = "openrazer";
                repo = "openrazer";
                tag = "v3.12.4";
                hash = "sha256-WgDYs0ehnzWlX/wvfur0UhFLbZv7jZ6FMybqDaFDuLg=";
              };
            });
          }
        );

      # Enable networking
      networking.networkmanager.enable = true;

      # Set your time zone.
      time.timeZone = "America/New_York";

      # Select internationalisation properties.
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

      # Enable periodic SSD trim.
      services.fstrim.enable = true;

      # Define a user account. Don't forget to set a password with ‘passwd’.
      users.users.stephanie = {
        isNormalUser = true;
        description = "Stephanie Daugherty";
        extraGroups = [
          "networkmanager"
          "wheel"
          "openrazer"
        ];
        openssh.authorizedKeys.keys = sshAuthorizedKeys;
      };

      users.users.root.openssh.authorizedKeys.keys = sshAuthorizedKeys;

      # nix-command and enable - flakes would go here too
      nix.settings.experimental-features = [ "nix-command" "flakes" ];

      # Automatic Nix garbage collection
      nix.gc = {
        automatic = lib.mkDefault true;
        dates = lib.mkDefault "weekly";
        persistent = lib.mkDefault true;
        options = lib.mkDefault "--delete-older-than 30d";
      };

      # Allow unfree packages
      nixpkgs.config.allowUnfree = true;

      # Pin openldap to a working version
#      nixpkgs.overlays = [
#        (final: prev: {
#          openldap = inputs.nixpkgs-stable.legacyPackages.${pkgs.system}.openldap;
#        })
#      ];

      # openldap workaround

        nixpkgs.overlays = [
          (_: prev: {
           openldap = prev.openldap.overrideAttrs {
             doCheck = !prev.stdenv.hostPlatform.isi686;
             };
           })
        ];

      # debugging symbols
      environment.enableDebugInfo = true;

      # security override for package vulerabilities
      nixpkgs.config.permittedInsecurePackages = [
        "olm-3.2.16"
        "electron-39.8.10"
        "deezer-enhanced-1.5.1"
      ];

      # gtk2 is marked broken in 26.11; it's only pulled in transitively by
      # zulu8 (Java 8, for legacy Minecraft/Prism Launcher support).
      nixpkgs.config.problems.handlers."gtk+".broken = "warn";

      # List packages installed in system profile.
      environment.systemPackages = with pkgs; [
        git
        vim
        wget
        curl
        nh
        traceroute
      ];

      # Enable the OpenSSH daemon.
      services.openssh.enable = true;

      # Firewall configuration
      networking.firewall.enable = false;

      # stateVersion
      system.stateVersion = "25.11";
    })

    (lib.mkIf config.myConfig.modules.common_desktop.enable {
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
        settings = {
          General = {
            Experimental = true;
            FastConnectable = true;
          };
          Policy = {
            AutoEnable = true;
          };
        };
      };

      services.fwupd.enable = true;
      services.printing.enable = true;

      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
        settings.publish = {
          disable-publishing = false;
          publish-addresses = true;
          publish-workstation = true;
        };
      };

      services.pulseaudio.enable = false;
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };

      xdg.portal = {
        enable = lib.mkDefault true;
        extraPortals = lib.mkDefault [ pkgs.xdg-desktop-portal-gtk ];
      };

      environment.systemPackages = with pkgs; [
        bitwarden-desktop
        clamtk
        mesa-demos
      ];
    })
  ];
}
