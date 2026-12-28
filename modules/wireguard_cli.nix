{
  pkgs,
  lib,
  config,
  ...
}:

{
  options.myConfig.modules.wireguard_cli.enable = lib.mkEnableOption "WireGuard VPN support";

  config = lib.mkIf config.myConfig.modules.wireguard_cli.enable {
    networking.wireguard.enable = true;

    # networking.wireguard.enable only loads the kernel module and installs
    # wireguard-tools when declarative interfaces are defined, so add them
    # explicitly for manually managed /etc/wireguard/*.conf and NetworkManager tunnels.
    boot.kernelModules = [ "wireguard" ];

    # Allow asymmetric routing for full-tunnel WireGuard configs if the firewall is enabled.
    networking.firewall.checkReversePath = lib.mkDefault "loose";

    environment.systemPackages = with pkgs; [
      wireguard-tools
    ];

    # Expose wg-quick@.service so `systemctl start wg-quick@<name>` works for any /etc/wireguard/<name>.conf.
    systemd.packages = [ pkgs.wireguard-tools ];

    # Pre-create /etc/wireguard with strict permissions for manually copied .conf files.
    systemd.tmpfiles.rules = [
      "d /etc/wireguard 0700 root root -"
    ];
  };
}
