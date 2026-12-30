{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

{
  options.myConfig.modules.dev_cli.enable = lib.mkEnableOption "CLI development tools";

  config = lib.mkIf config.myConfig.modules.dev_cli.enable {
    environment.systemPackages = with pkgs; [
      android-tools
      go
      uv
      nil
      claude-code
      nixfmt
      nixbit
      nix-health
      direnv
      nix-direnv
      starship
      upsun
      opentofu
      openbao
      (import inputs.nixpkgs-master {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      }).antigravity-cli
      (python3.withPackages (
        python-pkgs: with python-pkgs; [
          pandas
          requests
        ]
      ))
    ];
  };
}
