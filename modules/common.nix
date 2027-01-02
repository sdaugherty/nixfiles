{ config, pkgs, lib, inputs, ... }:

let
  sshAuthorizedKeys = [
    ''ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPmTkcqfVI29TNfSaLBs0sY37bF9GrXAuPN00C6zti/K stephanie@mystra''
    ''ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDqfv884JKbj4mt4n6lmqqzCFiZ08oV2vfXfOUCtviU7 stephanie@sune''
    ''ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAqlPyZQdXmfiiOdz8hYFqDWsrxn9eG34g6sWf0hskfn+WnZuYRXnBhVKSz8l6/h8NFoxs4L6BT5MOCHOjMX40F44C0+uHkZEAsVVExHpXO3zl4z7/zZcE7K7EsbgB7foGkTFVT35SmwyxrSVj8Hsdnyp+xgW1a6IZkG2UWlLIqCtKTvjfBoAGe7DzRDhUq64VrFlRnxToyn/Tw85jCO8y17wOfmA9oQlpK6frGSSKYFsftTukXdA+r7d1PODiosN6lQbh4xkpwvVqxlU+FXC/D86blrqVgGbqDqTrObWSKvubqcIRBZJYCXZe19fM61jff6tdt3J8nFLFY0EEK/oGrpaI2a9Ze46xSklY/uxpcTvareRDYfrhP1DKuq/bLsFF7riPzWOBh4H3y8niTMFfyIo5CRSpRbDZRchyxUYAuZKUdBJiAx6JBg/8fZUVjQp0LqnhAnHTVq6eATOuxSSFvMPiMojdAVfp3OrWtBDDr17XnlKnWQ7hgdFy10ncNKYhgj/vzRrH75tvF5H8kK05XEP4L4J60Fedx7zvueDZ1rIF/bihHc8Z+zxoDBUCkwqAKHIAxy8LHPQuiLEE17YfTsGF1qInSDGWOMH7yXevatZZVi87n7kd4cFnEUaTPX/6niTN1zqu47bKSx7KgkJkpYTak50HGPHEzuDvvtbcoFgcIDz8LEyPGMUQBvfg95LoI1cs2t/Lzn0LPuYbbqvV4buA2MsSl1utdtZG/KUvUK476k2VFtBUz2iaf55/DPB+TgdTHaeaz0s0L5JwDjkWKz+kEVNEGOMfjnErDNeIgykl8fg0BV7NsZR+a8lBz43X5mSPOHrEMafh+/IGVbiNrildbOyEXFSfvlVaumjiidcvuK/VDopjDecPtoyVfkrQ2VGMrVwWgK/CCn2rTiFBgJm5IRYAYdqUd/A4b5rAUTkT2Ge3pzXPlXF3JlUkHffTuShb8iEJ5xhUPbJWDt4PbzUVFX5nbuSMubdli107FaFW+2rvYMAFDIRZuAzR/vhyo3ys8czhLmSpXeuOC4BM1NSuCShrIOSN1pAFwMCDgQOU3y02VpI1k9u9+vXHJYqdohXXIFFEQqETW0v6pKnFR8/8EhULwalFNp15nuDqP9Op8fruLXDWu+D433wPf1I2Ukev4bwAlEM3tymcxO6cr2Uene7PShDaplvEcJrw8ca0kCiKyhHqWO1MUvUdDjsMNP1J7hkVdelR4E8wTiciOOyaEwjRDtb0q6kIrn+JEOaW+Fp+2Jpkq7OJoVTK41O8R8YNWgd8o3/iX3Iv+2/L8eiPjWzbmUCWNvqv9Qo3A8ONCjjh+sxEeYxXOD+8dVxj0IzM3+15HsATj2JlpF+SOg24EkjxAl5X+v/7hNjArxoN/9zTrzdiz6PXSylEAY0HPqRwE5BMum12D2R3JtXbv/IEdC2RPqAQt5kD1ORUu9YPbgdU4OrOmbQLc598q8KsYAN7pfEVFXmerl/t2umU2l+wp3Ke4xUTbWUPTWdiIgQ3JBtHD7g2dZc7b6yASanElxvvfRHVVtyVvClDVVjHqT727JLsKKuyr2MxAGXpfYNbpBeUIS9PKPUYJvxAAIE1cBdCy/1OjvYUWp6V78Q3MouQrnQS/2LS910ELIu8Z8wgXH/hH9L98IZsEcLXDJ6ghdTdoBFTPdF245IFOl9vWSv5lwMZVw9bF95hCTk67Ow22OXHjS9C7JmgIlchDBJzkjBwrG8p9OxuVV2VJ4/40Scf8zFTW51/Yr9UGybKg1fd0zUEx++qnoOYPwT+YBnh stephanie@mystra''
    ''ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVArlI+uPuR+AzXR41F1vXhGGrn0l9hqOON/L60ZPRv6DO3lyWEBQIaqcKdtpoQghMxR5X8Sx7C7GlCNTo+31AGd0Vz1cKA6bU81QMSxd5OQ8c9PyRNpGNaxyynhJALKVAvLPLrFAPC2HieGzMi//DH4ZGhVudYdQ50A1qtDAXQwb1dqYy/v3xm2Dr2HHz6dr01L7tYsQG2WasROo1RxbA8+fPwx+GQw0/3emMnxeYiEtPQfuXh8uCYyZbbkQpF5gEQmhMxr/4KMNDvoOzhRXKElPqn3+kO+KYzUUQ3lKMK8wDxxO84ohFt0rC7Fxx7gCpuNOkfw1I7w/Qlk0OzuY9ThupEreiRGgbCOudawO2baFzpAYt/7LYYaaCMmjsqcmp95HCGvurLvmhSjrluMzxP1BpZGMLTmF3uxErm+OFMKK985jiwFN7Rz/xyPjA2PAvMP1KYABCXs+jVl0eV8I9gmR/Ab5Y4nDqdC4Hrc0yIVzg9dTT1aZmImCCD3wBp1whzjH7kXlbTDMRbTKB7H262y/f5Ze6BiVbA8jULBgiJZ5E6eb2jMZw3xfZ3gna44m13Kbf8J23aGG+wrEnbSfzNJCc9GF4TkMe/p0tgarHBYKJasbegekzoFouU6hiVUfGBDfPzIwl5mN9ARvbl5rKfNe3jDTk/auurGOv+5QjvgOdHpdDTcTF398ahQyYtONfSZS4Fiwt6HGl5FnJ4SgOT/VCiGPcj+mS3+Vj3nSXSRlunMnjBXGPOshKCGAqcf4NXXog37wfs5L4HubTVSvRRh9+4j1iwPVMyseVYaDm/PQbtqtlyWGo90Gk4gToxouMjJUD7BtNT/KNLE+GnVuvqzfKACXIM0T9cCqrIErQnqRPLOYcARj/Fp27KJzR0gFdxpUj3JYGn0cZsZNG+MoDC94GD7uXyCdF21n+yGroGc382LB1bqWmjhPa/Np5xjP1r71DXaFnIUDX4WlcASou/aMlP7byYMGiNdGdSRZCk+x2P+3sAe/RWcGrNDFe3kBg7o4p8IzbnlPhlCz0Rc/C3aLF/fnDRynRgdfY7wlLbWWgfdOVfnEXTI1O/lXS8wvKJ8saTb5fJUfeOXjljLEhf/3Dtqkl30vuP0uRH1ZA+u3PkYjsqFFM0TJY9/JtKGabfblzJ8LyrGoKIACXAvmsf+JCm4pKdP58S/zURcrdeGeU7TfN1t3qkkeN+SECNzAHXkHCq2RTPs80zYCkyfiqD8laQZnHqy57GeIZHXl1WK1Zm2CoYpLxPXoS1XpkPD2wp89vamH4e2eoQM+p7DoIZI4exkpMs+3RPdUvcNn6skVp3FeUhLCgjP/yYYYlI0xsS7+j86ga2NFnkyedUDYJST1GOsQoAoRDNrHJaapj2nLH+Ecydg042aesjMqhWkeysT/IssLpahQTZFY9zSGeY3iqeG6wH9C2hTWt+38w4fPvGVvwO7lutZrvB1a4UFduKVkVlwnbkeQDtXhrx/oBwuPve4nt2a2HtA9slbUma9C+omrLbtPJIEBqDajETexAt6CSrJ1VY29dnmb5IU6+2b/WcYJExhuEpBNwlBD1Eoja9dNkFslUVNEtzG7taG/bgmXq+DVh1ubhxHm3wKD9oWoS9qwmrMQK9UijfYZHFkX77NJsuVTHUaVtn0WoxfQyNjf3pVSnnNpphzFjFdqD3b6jVQ6Jmw/gklMigiJfflSk6z09fDCn2qD3whdFPVJh7LzVnRBOLKrRaPRP9R021yicgX9qfN+l4em5GVs+6ex95h3uY41LcJzPo9tEtORGK stephanie@sune''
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

  options.myConfig = {
    modules = {
      common_cli.enable = lib.mkEnableOption "Common CLI services and applications";
      common_desktop.enable = lib.mkEnableOption "Common desktop services and applications";
    };
    amdgpuPhantomPlaneFix.enable = lib.mkEnableOption "Build Linux 7.4 (linuxPackages_latest) with the upstream amdgpu phantom-plane fix (drm/amd #6307/#6327)";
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
      # Hosts enabling myConfig.amdgpuPhantomPlaneFix build Linux 7.4 (linuxPackages_latest) with the
      # upstream one-line fix for the DCN 4.0.1 phantom-plane NULL dereference in dml21_program_dc_pipe
      # (drm/amd #6307/#6327). Other hosts stay on binary-cached linuxPackages_7_3 until 7.4.1+ lands.
      boot.kernelPackages =
        (
          if config.myConfig.amdgpuPhantomPlaneFix.enable then
            inputs.nixpkgs-kernel.legacyPackages.${pkgs.stdenv.hostPlatform.system}.linuxPackages_latest
          else
            inputs.nixpkgs-kernel.legacyPackages.${pkgs.stdenv.hostPlatform.system}.linuxPackages_7_3
        ).extend (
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

      boot.kernelPatches = lib.mkIf config.myConfig.amdgpuPhantomPlaneFix.enable [
        {
          name = "amdgpu-remove-phantom-streams-without-plane";
          patch = ../patches/amdgpu-remove-phantom-streams-without-plane.patch;
        }
      ];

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
          (import ../pkgs/libquotient/overlay.nix)
        ];

      # debugging symbols
      environment.enableDebugInfo = true;

      # security override for package vulerabilities
      nixpkgs.config.permittedInsecurePackages = [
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
