# Shared system configuration for all hosts (rhiannon, artoria).
# Host-specific settings (hardware, hostname, stateVersion) live in
# hosts/<host>/default.nix. Help is available in the configuration.nix(5)
# man page, on https://search.nixos.org/options and in the NixOS manual.
{
  config,
  pkgs,
  ...
}: {
  imports = [
    ../system/apps.nix
    ../system/boot.nix
    ../system/desktop.nix
    ../system/dev.nix
    ../system/locale.nix
    ../system/networking.nix
    ../system/services.nix
    ../system/users.nix
    ../system/util.nix
  ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Allow experimental features
  nix.settings.experimental-features = ["nix-command" "flakes"];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # system.stateVersion is set per host in hosts/<host>/default.nix
}
