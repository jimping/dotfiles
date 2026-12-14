# My personal dotfiles

My personal dotfiles for a Mac with Apple Silicon.

It contains the installation of some basic tools, some handy aliases and functions.

## Neuer Mac

1. In iCloud, App Store und 1Password anmelden, warten bis iCloud Drive den Ordner `Mac-Secrets` geladen hat.
2. [Homebrew](https://brew.sh) installieren, dann `eval "$(/opt/homebrew/bin/brew shellenv)"` und `brew install age`.
3. Per HTTPS klonen (der SSH-Key kommt erst mit Schritt 4):
   `git clone https://github.com/jimping/dotfiles.git ~/.dotfiles`
4. `~/.dotfiles/scripts/secrets-restore.sh` – fragt nach dem privaten age-Schlüssel aus 1Password („Mac-Secrets age-Schlüssel (dotfiles)“).
5. `cd ~/.dotfiles && git remote set-url origin git@github.com:jimping/dotfiles.git && ./bootstrap`

Zugangsdaten sichern: `secrets-backup` (verschlüsselt nach iCloud Drive, Dateiliste in `scripts/secrets-backup.sh`).

## Installation

You can install them by cloning the repository as `.dotfiles` in your home directory and running the bootstrap script.

```
git clone git@github.com:jimping/dotfiles.git .dotfiles
cd .dotfiles
./bootstrap
```

The bootstrap script can be run by cd-ing into the `.dotfiles` directory and performing this command:

```bash
./bootstrap
```

Secrets and machine-local env go in `~/.dotfiles-custom/shell/` (already sourced by `.zshrc`).

Feel free to create an issue on this repo if you have any questions about them.

![screenshot](https://jimping.github.io/dotfiles/screenshot.png)
