{ lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ./minecraft.nix
  ];

  networking.hostName = "istishia";

  # Enable the firewall on this public-facing server (OpenSSH opens TCP 22, and
  # minecraft.nix opens TCP 25565/25566 + UDP 24454/24455), while allowing all
  # inbound traffic from our trusted static IPv4 and IPv6 /48.
  networking.firewall = {
    enable = lib.mkForce true;
    extraCommands = ''
      iptables -w -A nixos-fw -s 50.236.192.46/32 -j nixos-fw-accept
      ip6tables -w -A nixos-fw -s 2001:559:873a::/48 -j nixos-fw-accept
    '';
  };

  boot.loader.systemd-boot.enable = false;
  boot.loader.grub.enable = true;
  boot.loader.efi.canTouchEfiVariables = false;

  myConfig.modules = {
    common_cli.enable = true;
    common_desktop.enable = false;
    apps_cli.enable = true;
    apps_desktop.enable = false;
    dev_cli.enable = true;
    dev_desktop.enable = false;
    grocy_cli.enable = false;
    gaming_desktop.enable = false;
    emulators_desktop.enable = false;
    kde_desktop.enable = false;
    nvidia_desktop.enable = false;
    amd_desktop.enable = false;
  };
}
