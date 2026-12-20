{
  config,
  pkgs,
  ...
}: {
  
  # Enable Steam
  programs.steam.enable = true;

  environment.systemPackages = with pkgs; [
  ];
}
