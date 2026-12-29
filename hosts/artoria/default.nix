# Desktop PC
{
  config,
  pkgs,
  ...
}: {
  imports = [
    ../common.nix
    ./hardware-configuration.nix
    ../../system/gaming.nix
    ../../system/music.nix
  ];

  networking.hostName = "Artoria";

  # AMD GPU: Mesa (OpenGL/Vulkan via RADV), 32-bit libraries for Steam and Wine,
  # amdgpu loaded early so the boot screen and LUKS prompt use the native resolution
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.amdgpu.initrd.enable = true;

  # Newest kernel instead of the LTS default: brings the latest amdgpu driver
  # fixes (GPU hangs "ring gfx timeout" in PoE2 on the RX 7900). If a new
  # kernel causes trouble, pick the previous generation in the boot menu.
  boot.kernelPackages = pkgs.linuxPackages_latest;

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

  # Bluetooth: GNOME already turns on hardware.bluetooth. The PC has two adapters:
  #   TP-Link USB dongle  2357:0604  RTL8761BU  <- the one I use
  #   onboard (Wi-Fi card) 0bda:0852  RTL8852CU  <- switched off here
  # With both active, which one GNOME picks can change between boots, and paired
  # devices only exist on the adapter they were paired with. Remove the rule
  # to use the onboard adapter again.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="0852", ATTR{authorized}="0"
  '';

  # Xbox controller over Bluetooth (TP-Link dongle), against dropped connections.
  # No xpadneo: with it, games under Proton no longer detected the Elite Series 2
  # controller (not even with Steam Input), the default driver works.
  # Keep the USB Bluetooth dongle from going into power saving, which drops
  # the connection to the controller
  boot.extraModprobeConfig = "options btusb enable_autosuspend=0";
  # BlueZ settings recommended by xpadneo for (re)connecting Xbox controllers
  hardware.bluetooth.settings.General = {
    Privacy = "device";
    JustWorksRepairing = "always";
    FastConnectable = true;
  };

  # TODO after installing: if the installer put more LUKS devices (e.g. swap)
  # into /etc/nixos/configuration.nix, copy those lines here, like on rhiannon:
  # boot.initrd.luks.devices."luks-<uuid>".device = "/dev/disk/by-uuid/<uuid>";

  # TODO after installing: take the value from the generated
  # /etc/nixos/configuration.nix and never change it afterwards.
  system.stateVersion = "26.11"; # Did you read the comment?
}
