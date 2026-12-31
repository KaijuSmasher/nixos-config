{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    git
    wget
    alejandra
    fastfetch
    eduvpn-client
    naps2
  ];

  # nh: Nix helper. Here it deletes old generations: once a day it keeps only
  # the 3 newest generations of every profile (system and Home Manager) and
  # then frees the disk space (garbage collection).
  # Also gives "nh os switch" / "nh home switch" as nicer rebuild commands.
  programs.nh = {
    enable = true;
    flake = "/home/kaijusmasher/.dotfiles";
    clean = {
      enable = true;
      dates = "daily";
      extraArgs = "--keep 3";
    };
  };
}
