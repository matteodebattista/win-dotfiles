# win-dotfiles

Le mie configurazioni di Windows 11, installabili su un altro PC con un doppio click.

## Installazione

```powershell
git clone <url-della-repo> win-dotfiles
```

poi doppio click su **`install.cmd`**. Lo script:

1. installa con winget GlazeWM (che include Zebar), AutoHotkey, Windows Terminal e PowerShell 7,
   e scarica il font FiraCode Nerd Font Mono;
2. copia le configurazioni al loro posto. I file gia' presenti e diversi vengono
   salvati in `~\.dotfiles-backup\<data>` prima di essere sovrascritti;
3. mette GlazeWM + Zebar e `adjust-pointer` in avvio automatico;
4. chiede se eseguire il debloat di Windows 11 (serve la conferma UAC).

Opzioni: `install.cmd -Debloat`, `install.cmd -SkipDebloat`, `install.cmd -SkipPackages`.

## Aggiornare la repo

Dopo aver modificato una configurazione sul PC:

```powershell
.\export.ps1
git add -A; git commit -m "..."
```

Per aggiungere un nuovo file o cartella da tenere sincronizzati basta una riga in `paths.ps1`.

## Contenuto

| Cartella | Cosa | Destinazione sul PC |
| --- | --- | --- |
| `glazewm/` | Config di GlazeWM | `~\.glzr\glazewm\` |
| `zebar/settings.json`, `zebar/.marketplace/` | Config di Zebar | `~\.glzr\zebar\` |
| `zebar/packs/` | Pack `iattaquer.attaquer` con le mie modifiche a JS e CSS | `%APPDATA%\zebar\downloads\` |
| `windows-terminal/` | Impostazioni di Windows Terminal | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_...\LocalState\` |
| `autohotkey/` | `mouse_tastiera.ahk` (mouse da tastiera), `adjust-pointer` (cursore al centro della finestra attiva) | `Documenti\` e `Documenti\AutoHotkey\` |
| `startup/` | `glazewm-zebar.bat` | Cartella Esecuzione automatica |
| `debloat/` | `ottimizza-windows11.ps1` | eseguito dalla repo, non copiato |

## Note

- Il debloat disattiva anche Windows Search, i servizi Xbox e rimuove varie app
  preinstallate: leggere `debloat/ottimizza-windows11.ps1` prima di lanciarlo su un PC nuovo.
- In `glazewm/config.yaml` i workspace 8 e 9 sono legati al secondo monitor.
- Il pack Zebar e' pensato per 1080p al 125% di scala.
- Il pack Zebar e' opera di [iAttaquer](https://github.com/iAttaquer/.glzr): tenerne conto
  prima di rendere pubblica la repo.
- `mouse_tastiera.ahk` non e' in avvio automatico: va lanciato a mano.
