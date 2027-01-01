{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
  ];

  networking.hostName = "mystra";

  # Emulate aarch64-linux via QEMU binfmt so mystra can build images/closures for waukeen.
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  # Workaround for amdgpu DCN 4.0.1 phantom-plane NULL pointer dereference in
  # dml21_program_dc_pipe (drm/amd #6307/#6327, still present on 7.3.11 and 7.4.0).
  # 0x20000 = DC_DISABLE_SUBVP_FAMS, which prevents phantom stream/plane allocation.
  # Remove once a kernel with the dc_state_remove_phantom_streams_and_planes fix lands.
  boot.kernelParams = [ "amdgpu.dcdebugmask=0x20000" ];

  services.wifiman-desktop.enable = true;

  environment.systemPackages = [
    (pkgs.callPackage ../../pkgs/serenade-converter.nix { })
    (pkgs.callPackage ../../pkgs/sir-launchalot.nix { })
  ];

  myConfig.modules = {
    common_cli.enable = true;
    common_desktop.enable = true;
    apps_cli.enable = true;
    apps_desktop.enable = true;
    dev_cli.enable = true;
    dev_desktop.enable = true;
    gaming_desktop.enable = true;
    emulators_desktop.enable = true;
    kde_desktop.enable = true;
    cinnamon_desktop.enable = false;
    niri_desktop.enable = false;
    nvidia_desktop.enable = false;
    amd_desktop.enable = true;
    watercooling_desktop.enable = true;
    input_remapper_desktop.enable = true;
    opendeck_desktop.enable = true;
    pin_auth_desktop.enable = true;
  };
}
