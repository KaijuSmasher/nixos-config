{pkgs, ...}: let
  # Reaper talks to PipeWire through its JACK interface for low latency.
  # Instead of the deprecated global services.pipewire.jack.enable, only Reaper
  # gets PipeWire's JACK libraries (what the pw-jack wrapper does). The desktop
  # entry starts "reaper" by name, so the menu launcher uses this wrapper too.
  # PIPEWIRE_QUANTUM sets the buffer: 256 samples at 48 kHz are about 5 ms.
  # Override it for one start, e.g. "PIPEWIRE_QUANTUM=128/48000 reaper".
  reaper-jack = pkgs.symlinkJoin {
    name = "reaper-pipewire-jack";
    paths = [pkgs.reaper];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/reaper \
        --prefix LD_LIBRARY_PATH : ${pkgs.pipewire.jack}/lib \
        --set-default PIPEWIRE_QUANTUM 256/48000
    '';
  };
in {
  environment.systemPackages = with pkgs; [
    # DAW for playing and recording (unfree, allowed via nixpkgs.config.allowUnfree)
    reaper-jack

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
