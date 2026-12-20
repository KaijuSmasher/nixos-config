# KaijuSmasher's NixOS-Config

Flake für zwei Rechner plus eine Home-Manager-Config, die auf beiden läuft.

| Flake-Eintrag | Hostname | Rechner |
|---|---|---|
| `rhiannon` | `rhiannon` | Laptop |
| `artoria` | `Artoria` | Desktop-PC (AMD-GPU) |
| `kaijusmasher` | – | Home Manager, auf beiden gleich |

## Aufbau

```
flake.nix
hosts/
  common.nix                 gemeinsame Systemconfig, importiert system/*
  rhiannon/default.nix       Hostname, LUKS-Swap, stateVersion
  rhiannon/hardware-configuration.nix
  artoria/default.nix        Hostname, AMD-Grafik, stateVersion
  artoria/hardware-configuration.nix   Platzhalter, wird auf dem PC erzeugt
system/                      Module für beide Hosts
home.nix, home/              Home Manager
```

Was nur einen Rechner betrifft (Hardware, LUKS-Geräte, Hostname, `system.stateVersion`), kommt nach `hosts/<host>/`. Alles andere nach `system/` oder `home/`.

Das Repo muss unter `~/.dotfiles` liegen: Neovim, WezTerm und Starship werden per `mkOutOfStoreSymlink` direkt dorthin verlinkt.

## Alltag

```bash
rebuild     # sudo nixos-rebuild switch --flake ~/.dotfiles#<hostname klein>
hm-switch   # home-manager switch --flake ~/.dotfiles#kaijusmasher
nix-fmt     # alejandra ~/.dotfiles
```

## Installation auf dem PC (artoria)

1. **NixOS installieren** mit dem grafischen Installer (GNOME, Verschlüsselung nach Wunsch). Benutzername `kaijusmasher`, sonst passen Home-Manager und die Symlinks nicht.

2. **Repo klonen:**
   ```bash
   nix-shell -p git --run "git clone https://github.com/KaijuSmasher/nixos-config.git ~/.dotfiles"
   ```

3. **Hardware-Config erzeugen** und den Platzhalter ersetzen:
   ```bash
   sudo nixos-generate-config --show-hardware-config > ~/.dotfiles/hosts/artoria/hardware-configuration.nix
   ```

4. **Werte aus der Installer-Config übernehmen.** In `/etc/nixos/configuration.nix` nachsehen und in `hosts/artoria/default.nix` eintragen:
   - `system.stateVersion` (genau den Wert, den der Installer geschrieben hat),
   - weitere `boot.initrd.luks.devices."luks-…"`-Zeilen, z. B. für verschlüsselten Swap (die Zeile für `/` steht schon in der Hardware-Config).

5. **Dateien bei git anmelden.** Flakes sehen nur Dateien, die git kennt:
   ```bash
   cd ~/.dotfiles && git add -A
   ```

6. **Systemconfig anwenden.** Flakes sind auf dem frischen System noch aus, darum einmal per Option. Hier `#artoria` ausschreiben, denn bis zum Neustart heißt der Rechner noch `nixos`:
   ```bash
   sudo nixos-rebuild switch --flake ~/.dotfiles#artoria --option experimental-features "nix-command flakes"
   ```

7. **Home Manager anwenden:**
   ```bash
   nix run home-manager/master -- switch --flake ~/.dotfiles#kaijusmasher
   ```

8. **Neu starten**, dann committen und pushen:
   ```bash
   cd ~/.dotfiles && git commit -am "artoria: Hardware-Config" && git push
   ```

Danach funktionieren `rebuild` und `hm-switch` wie auf dem Laptop.

## Was nicht in der Config steckt

Diese Dinge musst du selbst vom Laptop rüberholen oder neu einrichten:

- SSH-Keys (`~/.ssh`) bzw. neuen Key bei GitHub hinterlegen
- Obsidian-Vault, Anki-Profil, Firefox-Profil (oder Sync nutzen)
- Flatpak-Apps (`flatpak list` auf dem Laptop)
- GNOME-Einstellungen und aktivierte Extensions (die Pakete sind in der Config, aktivieren musst du sie in GNOME)
- eduroam/eduVPN-Profile
