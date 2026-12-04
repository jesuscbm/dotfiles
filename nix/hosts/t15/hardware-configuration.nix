# PLACEHOLDER. Replace during install with the generated file:
#   nixos-generate-config --root /mnt --show-hardware-config > nix/hosts/t15/hardware-configuration.nix
#
# It only exists so the flake evaluates before install. The mounts below match the
# disk plan in INSTALL.md (root formatted with label "nixos", existing ESP and swap kept).
{ lib, modulesPath, ... }:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.initrd.availableKernelModules = [ "xhci_pci" "nvme" "usb_storage" "sd_mod" ];
  boot.kernelModules = [ "kvm-intel" ];

  fileSystems."/" = { device = "/dev/disk/by-label/nixos"; fsType = "ext4"; };
  # Existing Windows/Arch ESP (only ~96 MB, which is why GRUB keeps kernels in /boot on root).
  fileSystems."/boot/efi" = {
    device = "/dev/disk/by-uuid/F460-8659";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };
  swapDevices = [ { device = "/dev/disk/by-uuid/0ec84d93-762b-4772-98ed-c5df2fd87d74"; } ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault true;
}
