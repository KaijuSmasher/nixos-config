{
  config,
  pkgs,
  ...
}: {
  # Enable Steam
  programs.steam = {
    enable = true;

    # Extra Proton versions, select per game: Properties -> Compatibility
    extraCompatPackages = with pkgs; [
      # GE-Proton: Proton with extra fixes (e.g. WebView2 for game launchers)
      proton-ge-bin
      # DW-Proton (Dawn Winery): fixes for gacha games, e.g. the black
      # cutscenes/ultimates in Reverse: 1999
      dwproton-bin
    ];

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
