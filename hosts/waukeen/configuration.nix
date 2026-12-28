{ lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
  ];

  networking.hostName = "waukeen";

  # Raspberry Pi 4 boots via VideoCore firmware -> U-Boot -> extlinux (not systemd-boot/GRUB).
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = false;
  boot.loader.grub.enable = false;
  boot.loader.generic-extlinux-compatible.enable = true;

  # Use the Hydra-tested default mainline LTS kernel for Raspberry Pi 4 stability
  # instead of linuxPackages_latest from common.nix.
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages;

  # Enable Btrfs support and zram swap (avoids SD card wear compared to swapfile).
  boot.supportedFilesystems = [ "btrfs" ];
  zramSwap.enable = true;

  environment.systemPackages = with pkgs; [
    btrfs-progs
  ];

  # Preserve and mount the external 8TB USB Btrfs drive at /mnt/shared.
  fileSystems."/mnt/shared" = {
    device = "/dev/disk/by-uuid/b418a879-d7ff-4363-a848-a5f904b6bec6";
    fsType = "btrfs";
    options = [
      "nofail"
      "x-systemd.device-timeout=15s"
    ];
  };

  # TFTP server serving netboot.xyz EFI images from /mnt/shared/tftp (UDP 69).
  services.atftpd = {
    enable = true;
    root = "/mnt/shared/tftp";
  };

  systemd.services.atftpd = {
    after = [ "mnt-shared.mount" ];
    wants = [ "mnt-shared.mount" ];
    unitConfig.RequiresMountsFor = "/mnt/shared";
  };

  # Publish waukeen.local over mDNS.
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

  myConfig.modules = {
    common_cli.enable = true;
    common_desktop.enable = false;
    apps_cli.enable = true;
    apps_desktop.enable = false;
    dev_cli.enable = true;
    dev_desktop.enable = false;
    gaming_desktop.enable = false;
    emulators_desktop.enable = false;
    kde_desktop.enable = false;
    nvidia_desktop.enable = false;
    amd_desktop.enable = false;
  };
}
