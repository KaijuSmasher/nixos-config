{
  config,
  pkgs,
  ...
}: {
  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Find network printers and scanners automatically (mDNS/Bonjour).
  # Printers that support AirPrint/IPP Everywhere (e.g. Canon TS4100i)
  # then show up in GNOME Settings -> Printers without a vendor driver.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Scanning: driverless network scanners (eSCL/AirScan, WSD),
  # use the "Document Scanner" app that comes with GNOME
  hardware.sane = {
    enable = true;
    extraBackends = [pkgs.sane-airscan];
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;
}
