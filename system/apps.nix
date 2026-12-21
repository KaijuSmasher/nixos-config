{
  config,
  pkgs,
  inputs,
  ...
}: {
  # Fallback browser in case Zen doesn't work
  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    discord
    spotify
    obsidian
    anki-bin
    ani-cli
    manga-tui

    # From the zen-browser flake input, see flake.nix
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
