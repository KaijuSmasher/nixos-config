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
  ];
}
