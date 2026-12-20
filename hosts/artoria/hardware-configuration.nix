# PLACEHOLDER: replace this file on the PC with the generated one:
#   sudo nixos-generate-config --show-hardware-config > ~/.dotfiles/hosts/artoria/hardware-configuration.nix
# Until then building "artoria" fails on purpose with the message below,
# so the placeholder is never installed by accident.
{...}: {
  assertions = [
    {
      assertion = false;
      message = "hosts/artoria/hardware-configuration.nix is still the placeholder. Generate it on the PC with nixos-generate-config (see README.md).";
    }
  ];
  nixpkgs.hostPlatform = "x86_64-linux";
}
