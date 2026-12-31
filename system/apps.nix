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

    # Reference image board, open source alternative to PureRef
    # (the pureref package currently fails: upstream file changed, hash mismatch)
    beeref

    # From the zen-browser flake input, see flake.nix
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
