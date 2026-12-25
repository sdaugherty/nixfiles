let
  mkBootDisk = device: espMountpoint: {
    type = "disk";
    inherit device;
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = espMountpoint;
            mountOptions = [
              "umask=0077"
              "nofail"
            ];
          };
        };
        btrfs = {
          size = "100%";
        };
      };
    };
  };
in
{
  disko.devices = {
    disk = {
      disk0 = mkBootDisk "/dev/disk/by-id/ata-HGST_HUS726020ALA610_N4G4B78Y" "/boot";
      disk1 = mkBootDisk "/dev/disk/by-id/ata-HGST_HUS726020ALA610_N4G3BW2Y" "/boot-1";
      disk2 = mkBootDisk "/dev/disk/by-id/ata-HGST_HUS726020ALA610_N4G3E34Y" "/boot-2";
      disk3 = {
        type = "disk";
        device = "/dev/disk/by-id/ata-HGST_HUS726020ALA610_K5GZ3S8A";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot-3";
                mountOptions = [
                  "umask=0077"
                  "nofail"
                ];
              };
            };
            btrfs = {
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [
                  "-f"
                  "-L"
                  "nixos"
                  "-d"
                  "raid10"
                  "-m"
                  "raid10"
                  "/dev/disk/by-partlabel/disk-disk0-btrfs"
                  "/dev/disk/by-partlabel/disk-disk1-btrfs"
                  "/dev/disk/by-partlabel/disk-disk2-btrfs"
                ];
                subvolumes = {
                  "/root" = {
                    mountpoint = "/";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "/home" = {
                    mountpoint = "/home";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "/nix" = {
                    mountpoint = "/nix";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "/var/log" = {
                    mountpoint = "/var/log";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
