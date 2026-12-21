{
  config,
  pkgs,
  ...
}: {
  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };

  # Configure console keymap
  console.keyMap = "us-acentos";

  # Japanese input: IBus with Mozc. GNOME already uses IBus, this adds the
  # Japanese engine. Add it in GNOME Settings -> Keyboard -> Input Sources
  # -> "Japanese (Mozc)", switch with Super+Space
  i18n.inputMethod = {
    enable = true;
    type = "ibus";
    ibus.engines = with pkgs.ibus-engines; [mozc];
  };

  # Fonts with Japanese characters (kanji, kana)
  fonts.packages = with pkgs; [
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];

  # Kanji look slightly different in Japanese and Chinese. Without this the
  # Chinese variant can show up, so prefer the Japanese Noto fonts after the
  # NixOS defaults (DejaVu) for everything DejaVu doesn't cover
  fonts.fontconfig.defaultFonts = {
    sansSerif = ["DejaVu Sans" "Noto Sans CJK JP"];
    serif = ["DejaVu Serif" "Noto Serif CJK JP"];
    monospace = ["DejaVu Sans Mono" "Noto Sans Mono CJK JP"];
  };
}
