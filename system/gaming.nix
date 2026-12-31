{
  config,
  pkgs,
  ...
}: let
  # Plain Wine (no Lutris/umu/Proton container) for Battle.net and WoW.
  # Under Lutris with GE-Proton the Battle.net installer failed, because it
  # could not read drive information inside Steam's runtime container.
  wine = pkgs.wineWow64Packages.staging;
  battlenetPrefix = "/mnt/games/battlenet-wine";

  # "battlenet" starts Battle.net from its own Wine prefix
  battlenet = pkgs.writeShellScriptBin "battlenet" ''
    export WINEPREFIX="''${WINEPREFIX:-${battlenetPrefix}}"
    exec ${wine}/bin/wine "$WINEPREFIX/drive_c/Program Files (x86)/Battle.net/Battle.net Launcher.exe" "$@"
  '';

  battlenetDesktop = pkgs.makeDesktopItem {
    name = "battlenet";
    desktopName = "Battle.net";
    exec = "battlenet";
    icon = "applications-games";
    categories = ["Game"];
  };
in {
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
    # Kept as a fallback, Battle.net now runs with plain Wine (see above)
    lutris

    # Wine + winetricks for Battle.net/WoW (prefix: /mnt/games/battlenet-wine)
    wine
    winetricks
    battlenet
    battlenetDesktop

    wowup-cf
    xivlauncher
  ];
}
