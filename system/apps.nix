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

    # From the zen-browser flake input, see flake.nix
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
