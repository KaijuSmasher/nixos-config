{
  config,
  pkgs,
  inputs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    discord
    spotify
    obsidian
    anki-bin
    ani-cli
    manga-tui

    # Reference image boards, both installed to compare:
    # PureRef (proprietary) and BeeRef (open source alternative)
    pureref
    beeref

    # Digital painting, native on Linux, good pen tablet support under Wayland
    krita

    # From the zen-browser flake input, see flake.nix
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
