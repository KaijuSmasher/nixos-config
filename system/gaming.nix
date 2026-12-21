{
  config,
  pkgs,
  ...
}: {
  # Enable Steam
  programs.steam.enable = true;

  environment.systemPackages = with pkgs; [
    # Game launcher for non-Steam games, runs them through Wine.
    # Used for Battle.net (WoW): install via Lutris' "Battle.net" script
    lutris
    wowup-cf
    xivlauncher
  ];
}
