{
  config,
  pkgs,
  ...
}: {
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."kaijusmasher" = {
    isNormalUser = true;
    description = "KaijuSmasher";
    extraGroups = ["networkmanager" "wheel" "scanner" "lp"]; # scanner, lp: scanning and printing
    packages = with pkgs; [
      #  thunderbird
    ];
  };
}
