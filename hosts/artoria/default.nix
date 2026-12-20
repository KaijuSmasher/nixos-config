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

  # TODO after installing: if the installer put more LUKS devices (e.g. swap)
  # into /etc/nixos/configuration.nix, copy those lines here, like on rhiannon:
  # boot.initrd.luks.devices."luks-<uuid>".device = "/dev/disk/by-uuid/<uuid>";

  # TODO after installing: take the value from the generated
  # /etc/nixos/configuration.nix and never change it afterwards.
  system.stateVersion = "26.11"; # Did you read the comment?
}
