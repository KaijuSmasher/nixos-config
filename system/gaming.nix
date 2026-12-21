{
  config,
  pkgs,
  ...
}: {
  # Enable Steam
  programs.steam = {
    enable = true;

    # GE-Proton: Proton with extra fixes (e.g. WebView2 for game launchers).
    # Select it per game: Properties -> Compatibility
    extraCompatPackages = [pkgs.proton-ge-bin];

    # protontricks: run Winetricks or Windows installers inside a game's Proton
    # prefix, e.g. protontricks-launch --appid <id> installer.exe
    protontricks.enable = true;
  };

  environment.systemPackages = with pkgs; [
    # Game launcher for non-Steam games, runs them through Wine.
    # Used for Battle.net (WoW): install via Lutris' "Battle.net" script
    lutris
    wowup-cf
    xivlauncher
  ];
}
