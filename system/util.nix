{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    git
    wget
    alejandra
    fastfetch
    eduvpn-client
    naps2
  ];
}
