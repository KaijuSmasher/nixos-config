# Desktop PC
{config, ...}: {
  imports = [
    ../common.nix
    ./hardware-configuration.nix
    ../../system/gaming.nix
  ];

  networking.hostName = "Artoria";

  # AMD GPU: Mesa (OpenGL/Vulkan via RADV), 32-bit libraries for Steam and Wine,
  # amdgpu loaded early so the boot screen and LUKS prompt use the native resolution
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.amdgpu.initrd.enable = true;

  # Second SSD (nvme0n1p1, ext4, label "games"), mounted at boot.
  # nofail: boot continues normally if the drive is missing or broken.
  fileSystems."/mnt/games" = {
    device = "/dev/disk/by-uuid/53742de1-d86b-49dc-9629-2093a034f235";
    fsType = "ext4";
    options = ["nofail"];
  };

  # Make the mounted drive's root folder belong to me, so Steam and I can
  # write there without sudo
  systemd.tmpfiles.rules = ["d /mnt/games 0755 kaijusmasher users -"];

  # TODO after installing: if the installer put more LUKS devices (e.g. swap)
  # into /etc/nixos/configuration.nix, copy those lines here, like on rhiannon:
  # boot.initrd.luks.devices."luks-<uuid>".device = "/dev/disk/by-uuid/<uuid>";

  # TODO after installing: take the value from the generated
  # /etc/nixos/configuration.nix and never change it afterwards.
  system.stateVersion = "26.11"; # Did you read the comment?
}
