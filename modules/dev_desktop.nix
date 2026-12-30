{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

{
  options.myConfig.modules.dev_desktop.enable = lib.mkEnableOption "Desktop development tools";

  config = lib.mkIf config.myConfig.modules.dev_desktop.enable {
    nixpkgs.overlays = [ inputs.claude-desktop.overlays.default ];
    nixpkgs.config.android_sdk.accept_license = true; # required for android-studio

    environment.systemPackages =
      let
        nixpkgsMaster = import inputs.nixpkgs-master {
          system = pkgs.stdenv.hostPlatform.system;
          config.allowUnfree = true;
        };
        nixpkgsUnstable = import inputs.nixpkgs-unstable {
          system = pkgs.stdenv.hostPlatform.system;
          config.allowUnfree = true;
        };
      in
      with pkgs; [
        webstorm
        rust-rover
        pycharm
        intellij-idea
        goland
        dataspell
        datagrip
        android-studio
        nixpkgsUnstable.vscode.fhs
        claude-desktop-fhs
        nixpkgsMaster.antigravity-hub
        nixpkgsMaster.antigravity-ide-fhs
        (pkgs.callPackage ../pkgs/strata-desktop.nix { })
        nixpkgsUnstable.strata-cli
        nerd-fonts.hack
        nerd-fonts.jetbrains-mono
        nerd-fonts.fira-mono
        nerd-fonts.fira-code
      ];
  };
}
