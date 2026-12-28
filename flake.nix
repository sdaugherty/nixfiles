{
  description = "A NixOS configuration with flakes";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-kernel.follows = "nixpkgs";
    nixpkgs-master.url = "github:nixos/nixpkgs/master";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/b86751bc4085f48661017fa226dee99fab6c651b";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    affinity-nix.url = "github:mrshmllow/affinity-nix";
    claude-desktop.url = "github:aaddrick/claude-desktop-debian";
    hytale-launcher.url = "github:JPyke3/hytale-launcher-nix";
    nix-minecraft = {
      url = "github:Infinidoge/nix-minecraft";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Do not set inputs.nixpkgs.follows here - upstream warns it causes hash
    # mismatches in the package's fixed-output derivations.
    opendeck-nix.url = "github:Kitt3120/opendeck-nix";
    unifi-desktop-nix.url = "github:KristijanZic/unifi-desktop-nix";
  };

  outputs = { self, nixpkgs, nixpkgs-master, nixpkgs-unstable, home-manager, ... }@inputs: {
    # speechSupport pulls in piper-tts -> pyopenjtalk-plus, whose test suite
    # is currently broken in nixpkgs-master. Disable it until that's fixed.
    packages.x86_64-linux.calibre = nixpkgs-unstable.legacyPackages.x86_64-linux.calibre.override {
      speechSupport = false;
    };
    packages.aarch64-linux.waukeen-sd-image =
      (nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.hostPlatform = "aarch64-linux"; }
          "${nixpkgs}/nixos/modules/installer/sd-card/sd-image-aarch64.nix"
          ./hosts/waukeen/configuration.nix
          {
            boot.supportedFilesystems.zfs = nixpkgs.lib.mkForce false;
            sdImage.compressImage = true;
          }
        ];
      }).config.system.build.sdImage;
    nixosConfigurations = {
      mystra = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.hostPlatform = "x86_64-linux"; }
          inputs.unifi-desktop-nix.nixosModules.wifiman-desktop
          ./hosts/mystra/configuration.nix
        ];
      };
      sune = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.hostPlatform = "x86_64-linux"; }
          inputs.unifi-desktop-nix.nixosModules.wifiman-desktop
          ./hosts/sune/configuration.nix
        ];
      };
      akadi = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.hostPlatform = "x86_64-linux"; }
          ./hosts/akadi/configuration.nix
        ];
      };
      waukeen = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.hostPlatform = "aarch64-linux"; }
          ./hosts/waukeen/configuration.nix
        ];
      };
      lathander = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.hostPlatform = "x86_64-linux"; }
          inputs.disko.nixosModules.disko
          ./hosts/lathander/configuration.nix
        ];
      };
      istishia = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.hostPlatform = "x86_64-linux"; }
          ./hosts/istishia/configuration.nix
        ];
      };
    };
  };
}
