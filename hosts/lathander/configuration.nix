{ lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disko-config.nix
    ../../modules/common.nix
  ];

  networking.hostName = "lathander";

  # Mirrored UEFI GRUB across all 4 drives using the UEFI fallback path
  # (\EFI\BOOT\BOOTX64.EFI) so the server boots even if NVRAM resets or a drive fails.
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = false;
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
    copyKernels = true;
    devices = [ ];
    mirroredBoots = [
      { path = "/boot"; devices = [ "nodev" ]; }
      { path = "/boot-1"; devices = [ "nodev" ]; }
      { path = "/boot-2"; devices = [ "nodev" ]; }
      { path = "/boot-3"; devices = [ "nodev" ]; }
    ];
  };

  # Fast compressed RAM swap (avoids swap partition failure modes on HDD RAID).
  zramSwap.enable = true;

  # Periodic Btrfs scrub for RAID10 data integrity.
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

  # Mount Btrfs subvolumes by filesystem label rather than a single disk's partlabel
  # so any surviving disk in the RAID10 array can resolve the root filesystem.
  fileSystems = {
    "/".device = lib.mkForce "/dev/disk/by-label/nixos";
    "/home".device = lib.mkForce "/dev/disk/by-label/nixos";
    "/nix".device = lib.mkForce "/dev/disk/by-label/nixos";
    "/var/log".device = lib.mkForce "/dev/disk/by-label/nixos";
  };

  # OVH dedicated server networking: match primary 10GbE NIC by MAC address.
  networking.useDHCP = false;
  networking.networkmanager.enable = lib.mkForce false;
  systemd.network.enable = true;
  systemd.network.networks."10-eno3" = {
    matchConfig.MACAddress = "0c:c4:7a:cb:00:4c";
    networkConfig = {
      DHCP = "ipv4";
      IPv6AcceptRA = false;
    };
    address = [
      "2607:5300:61:bdb::1/128"
    ];
    routes = [
      {
        Destination = "::/0";
        Gateway = "2607:5300:61:bff:ff:ff:ff:ff";
        GatewayOnLink = true;
      }
    ];
  };
  services.resolved.enable = true;

  # Enable the firewall on this public-facing server (OpenSSH opens TCP 22 automatically),
  # and allow all inbound traffic from our trusted static IPv4 and IPv6 /48.
  networking.firewall = {
    enable = lib.mkForce true;
    extraCommands = ''
      iptables -w -A nixos-fw -s 50.236.192.46/32 -j nixos-fw-accept
      ip6tables -w -A nixos-fw -s 2001:559:873a::/48 -j nixos-fw-accept
    '';
  };

  # Key-only SSH access for both root and stephanie.
  services.openssh.settings = {
    PermitRootLogin = "prohibit-password";
    PasswordAuthentication = false;
  };
  users.users.stephanie.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPmTkcqfVI29TNfSaLBs0sY37bF9GrXAuPN00C6zti/K stephanie@mystra"
  ];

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
