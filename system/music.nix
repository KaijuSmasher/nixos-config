{pkgs, ...}: {
  # Low latency audio for Reaper and plugins through PipeWire's JACK interface
  services.pipewire.jack.enable = true;

  environment.systemPackages = with pkgs; [
    # DAW for playing and recording (unfree, allowed via nixpkgs.config.allowUnfree)
    reaper

    # Run Windows VST2/VST3 plugins (e.g. Guitar Rig 7) in Linux hosts like Reaper
    yabridge
    yabridgectl
    # The Wine version yabridge is built against. Use this "wine" for the
    # plugin prefix, a different Wine version breaks yabridge
    wineWow64Packages.yabridge
    winetricks

    # Settings for Focusrite Scarlett audio interfaces (Scarlett Solo 3rd Gen)
    alsa-scarlett-gui
  ];
}
