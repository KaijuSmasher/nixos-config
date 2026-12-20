# Laptop
{config, ...}: {
  imports = [
    ../common.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "rhiannon";

  # Encrypted swap partition (the root LUKS device is in hardware-configuration.nix)
  boot.initrd.luks.devices."luks-e421433e-454f-44ad-8fc3-352fe67c68b5".device = "/dev/disk/by-uuid/e421433e-454f-44ad-8fc3-352fe67c68b5";

  # First NixOS version installed on this machine. Never change it,
  # see `man configuration.nix` (system.stateVersion).
  system.stateVersion = "26.05"; # Did you read the comment?
}
