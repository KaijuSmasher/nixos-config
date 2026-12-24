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
- Mozc startet in Hiragana: in `~/.config/mozc/ibus_config.textproto` `active_on_launch: True` setzen, dann `ibus restart`
- Einstellungen der Spiele unter Proton, siehe nächster Abschnitt

## Spiele unter Proton (artoria)

Diese Einstellungen liegen in den Wine-Umgebungen von Steam (eine pro Spiel unter `/mnt/games/steam/steamapps/compatdata/<App-ID>/`), nicht in der Nix-Config. Nach einem Neuaufsetzen oder wenn du eine Umgebung löschst, musst du sie wiederholen. Alle Befehle bei **beendetem Spiel** ausführen.

### Allgemein

- **Steam richtig neu starten** (Fenster schließen reicht nicht), damit z. B. neue Proton-Versionen in der Liste auftauchen:

  ```bash
  steam -shutdown
  ```

- **Proton-Versionen aus der Config** (`system/gaming.nix`): GE-Proton und dwproton. Pro Spiel unter *Eigenschaften → Kompatibilität* wählen.
- **WebView2-Installer**: einmal auf der [WebView2-Seite von Microsoft](https://developer.microsoft.com/microsoft-edge/webview2/) den *Evergreen Standalone Installer* für **x64** nach `~/Downloads` laden (nicht den Bootstrapper). Die Befehle unten erwarten ihn als `~/Downloads/MicrosoftEdgeWebView2RuntimeInstallerX64.exe`.
- **Nur WebView2 auf Windows 7, der Rest auf Windows 10.** WebView2 braucht unter Wine „Windows 7“. Stellst du aber die ganze Umgebung darauf um, nehmen Spiele alte Windows-Schnittstellen. Bei Reverse: 1999 blieben deshalb alle Videos schwarz. Die Befehle unten stellen die Umgebung auf Windows 10 und nur `msedgewebview2.exe` auf Windows 7. Das ist dasselbe wie in `winecfg` unter *Anwendungen*. Prüfen kannst du es so (es muss `Version REG_SZ win7` erscheinen), sonst geht es auch per Hand über `protontricks <App-ID> winecfg` → *Anwendungen* → `msedgewebview2.exe` hinzufügen → Windows 7:

  ```bash
  protontricks -c 'wine reg query "HKCU\Software\Wine\AppDefaults\msedgewebview2.exe"' <App-ID>
  ```

- **Logs zur Fehlersuche**: `PROTON_LOG=1` vor die Startoption setzen, dann landet das Proton-Log in `~/steam-<App-ID>.log`. Unity-Spiele schreiben zusätzlich ein eigenes `Player.log` unter `…/compatdata/<App-ID>/pfx/drive_c/users/steamuser/AppData/LocalLow/<Hersteller>/<Spiel>/`.

### Reverse: 1999 (App-ID 3092660)

1. In Steam: *Eigenschaften → Kompatibilität* → **dwproton**. Ältere Proton-Versionen als 11 starten das Spiel nicht mehr.
2. Spiel einmal starten (der Launcher darf weiß sein) und beenden.
3. WebView2 installieren und warten, bis der Befehl fertig ist:

   ```bash
   protontricks-launch --appid 3092660 ~/Downloads/MicrosoftEdgeWebView2RuntimeInstallerX64.exe
   ```

4. Umgebung auf Windows 10:

   ```bash
   protontricks 3092660 win10
   ```

5. Nur WebView2 auf Windows 7:

   ```bash
   protontricks -c 'wine reg add "HKCU\Software\Wine\AppDefaults\msedgewebview2.exe" /v Version /t REG_SZ /d win7 /f' 3092660
   ```

6. In Steam: *Eigenschaften → Allgemein → Startoptionen*:

   ```
   WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS="--disable-gpu --disable-gpu-compositing --no-sandbox" %command%
   ```

   Bleibt der Launcher damit weiß, diese Variante nehmen:

   ```
   WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS="--in-process-gpu --no-sandbox" %command%
   ```

7. Im Spiel unter *Grafik* **Video Playback** auf **ON**.

Hintergrund: Mit der ganzen Umgebung auf Windows 7 spielt das Video-Plugin AVPro die Videos über DirectShow ab, das nur bis 1080p kann, und Ultimates und Zwischensequenzen bleiben schwarz. Die LAV Filters (`protontricks 3092660 lavfilters`) sind installiert, waren aber nicht die Lösung. Sie stören nicht.

### Girls' Frontline 2: Exilium (App-ID 3308670)

1. In Steam: *Eigenschaften → Kompatibilität* → **GE-Proton** oder **dwproton**. Laut ProtonDB macht Proton Experimental den Login kaputt.
2. Spiel einmal starten und beenden.
3. WebView2 installieren und warten, bis der Befehl fertig ist:

   ```bash
   protontricks-launch --appid 3308670 ~/Downloads/MicrosoftEdgeWebView2RuntimeInstallerX64.exe
   ```

4. Umgebung auf Windows 10:

   ```bash
   protontricks 3308670 win10
   ```

5. Nur WebView2 auf Windows 7:

   ```bash
   protontricks -c 'wine reg add "HKCU\Software\Wine\AppDefaults\msedgewebview2.exe" /v Version /t REG_SZ /d win7 /f' 3308670
   ```

6. In Steam: *Eigenschaften → Allgemein → Startoptionen*:

   ```
   WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS="--in-process-gpu --no-sandbox" %command%
   ```

7. **Login**: Nicht „Start“ im Hauptmenü nehmen, sondern den **dritten Knopf am linken Rand**. Das Spiel friert kurz ein, dann geht das HaoPlay-Anmeldefenster auf. Es zeichnet sich teils nur neu, wenn sich die Maus bewegt, also mehrmals klicken und die Maus bewegen.
8. Käufe im Spiel laufen vermutlich über das Steam-Overlay (noch nicht getestet): *Eigenschaften → Allgemein* → Steam-Overlay aktiviert lassen. Kommt stattdessen ein WebView2-Fenster, gilt derselbe Maus-Trick wie beim Login.

### Zenless Zone Zero (App-ID 4162040)

- Läuft mit dem Standard-Proton.
- Erster Start: bei der Anmeldung den **QR-Code** wählen und mit dem Handy per Google bestätigen. Wer im Steam-Launcher die Gmail-Adresse eintippt, legt einen neuen, leeren HoYoverse-Account an.
- Reagiert der Controller nicht: *Eigenschaften → Controller* → Steam Input nicht erzwingen („Standardeinstellungen“ oder „deaktivieren“).

### Battle.net und WoW (Lutris)

Battle.net läuft über Lutris (`system/gaming.nix`), installiert mit dem offiziellen Lutris-Skript nach `/mnt/games/battlenet`. Das Skript setzt GE-Proton als Wine-Version und die DLL-Überschreibung `locationapi = d` schon selbst.

1. **Hardwarebeschleunigung einschalten**, sonst bleibt das Fenster schwarz und zeichnet sich nur beim Drüberfahren mit der Maus. Battle.net beenden und die Datei öffnen:

   ```bash
   gnome-text-editor "/mnt/games/battlenet/drive_c/users/steamuser/AppData/Roaming/Battle.net/Battle.net.config"
   ```

   Im Abschnitt `"Client"` muss die Zeile genau **einmal** stehen, mit `true`:

   ```
   "HardwareAcceleration": "true",
   ```

   Findest du die Datei nicht, such sie mit:

   ```bash
   find /mnt/games/battlenet -name "Battle.net.config"
   ```

2. **Über Wayland statt XWayland starten**, die Oberfläche läuft damit viel flüssiger. In Lutris: Rechtsklick auf Battle.net → *Konfigurieren* → *System-Optionen* → *Umgebungsvariablen*:

   | Schlüssel | Wert |
   |---|---|
   | `PROTON_ENABLE_WAYLAND` | `1` |

   Spiele, die du aus Battle.net startest, erben die Einstellung. Zickt WoW (Mausfang, Vollbild, Fensterposition), testweise wieder entfernen.

3. **Passwörter nicht direkt aus Zen oder einem Passwortmanager einfügen.** Das hängt Battle.net komplett auf, weil diese Programme Passwörter in der Zwischenablage besonders markieren. Erst in den Texteditor einfügen, dort neu kopieren und dann einfügen. Oder einmal abtippen und „Angemeldet bleiben“ anhaken.

Hängt Battle.net, beendest du es in Lutris mit *Stop* oder im Terminal:

```bash
pkill -9 -i -f "battle.net|agent.exe"
```

Für Addons: WowUp (`wowup-cf`) auf den WoW-Ordner `/mnt/games/battlenet/drive_c/Program Files (x86)/World of Warcraft` zeigen lassen.
