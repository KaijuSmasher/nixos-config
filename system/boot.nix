{config, ...}: {
  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  # Only show the 3 newest system generations in the boot menu
  # (old generations themselves are deleted by nh clean, see system/util.nix)
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.loader.efi.canTouchEfiVariables = true;

  # LUKS devices are host-specific, see hosts/<host>/
}
