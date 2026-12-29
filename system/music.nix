{pkgs, ...}: let
  # JACK programs (Reaper, Guitarix) talk to PipeWire through its JACK interface
  # for low latency. Instead of the deprecated global services.pipewire.jack.enable,
  # only these programs get PipeWire's JACK libraries (what the pw-jack wrapper does).
  # Their desktop entries start the program by name, so the menu launchers use
  # the wrapper too. PIPEWIRE_QUANTUM sets the buffer: 256 samples at 48 kHz are
  # about 5 ms. Override it for one start, e.g. "PIPEWIRE_QUANTUM=128/48000 reaper".
  # LV2_PATH lets the programs find the LV2 plugins (NAM, Guitarix) installed below.
  withPipewireJack = pkg: bin:
    pkgs.symlinkJoin {
      name = "${bin}-pipewire-jack";
      paths = [pkg];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/${bin} \
          --prefix LD_LIBRARY_PATH : ${pkgs.pipewire.jack}/lib \
          --set-default PIPEWIRE_QUANTUM 256/48000 \
          --set-default LV2_PATH /run/current-system/sw/lib/lv2
      '';
    };
in {
  environment.systemPackages = with pkgs; [
    # DAW for playing and recording (unfree, allowed via nixpkgs.config.allowUnfree)
    (withPipewireJack reaper "reaper")

    # Amp simulation, native Linux, no Wine:
    # Neural Amp Modeler: LV2 plugin that loads .nam amp/pedal profiles
    # (free profiles e.g. on tone3000.com)
    neural-amp-modeler-lv2
    # Guitarix: standalone amp/effects rack and LV2 plugins
    (withPipewireJack guitarix "guitarix")

    # Settings for Focusrite Scarlett audio interfaces (Scarlett Solo 3rd Gen)
    alsa-scarlett-gui
  ];

  # Link the LV2 plugins of the packages above to /run/current-system/sw/lib/lv2
  environment.pathsToLink = ["/lib/lv2"];
}
