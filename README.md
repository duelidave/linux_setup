# linux_setup

Dotfiles und Setup für Ubuntu 24.04 LTS (zsh, tmux, Neovim).

## Neues System aufsetzen

```bash
sudo apt install -y git
git clone https://github.com/duelidave/linux_setup.git ~/dev/linux_setup
~/dev/linux_setup/setup/setup-ubuntu.sh
```

Fragt nach dem Backup-Ordner, läuft sonst durch. Mehrfaches Ausführen ist ok.
Danach **neu einloggen**.

## Danach manuell

```bash
ssh-keygen -t ed25519 -C "david@myllers-online.de"
ssh-copy-id nas && ssh-copy-id saturn
gh auth login
npm install -g @anthropic-ai/claude-code
```

In tmux: `prefix + I` (Plugins installieren).
In nvim: `:Lazy restore`, `:TSUpdate`, `:checkhealth`.

Per Hand zu installieren: JetBrains Toolbox · Cursor · ProtonVPN ·
Guitar Pro 8 (Wine, Kauf-Account) · Battle.net (via Lutris, Blizzard-Login)
(GNOME Extensions, Theme, Icons, Cursor, Fonts laufen über `appearance/`, siehe unten.)

Automatisiert: Firefox (snap), Steam, Lutris, TeamSpeak3-Client (Tarball nach
`~/dev/applications/`).

## Aussehen / Theming

Theme-Auswahl liegt in `appearance/themes.conf`.

```bash
~/dev/linux_setup/appearance/install-appearance.sh                 # GTK-Theme: Tokyonight
~/dev/linux_setup/appearance/install-appearance.sh --theme nordic  # GTK-Theme: Nordic
```

Installiert: GTK-Theme (Tokyonight/Nordic), Icon-Theme (Tela), Terminal-Font
(DM Mono + Symbols Nerd Font Mono als Icon-Fallback per Fontconfig), GNOME
Extensions aus `themes.conf` (via `gext`), deaktiviert `ubuntu-dock` (Konflikt
mit Dash to Panel), verlinkt `.desktop`-Overrides aus `appearance/applications/`
nach `~/.local/share/applications/` (Icon-Fixes fuer Apps ohne Tela-Icon).
Cursor bleibt GNOME-Standard.

Optional Terminator-Themes:

```bash
pip install requests
mkdir -p ~/.config/terminator/plugins
wget https://git.io/v5Zww -O ~/.config/terminator/plugins/terminator-themes.py
```

## Einzelne Komponenten verlinken

```bash
REPO=~/dev/linux_setup

ln -sfn $REPO/zsh/.zshrc ~/.zshrc
ln -sfn $REPO/tmux/.tmux.conf ~/.tmux.conf

mkdir -p ~/.config/terminator
ln -sfn $REPO/terminator/.config/terminator/config ~/.config/terminator/config

mkdir -p ~/.config/nvim
for item in $REPO/nvim/*; do
    ln -sfn "$item" ~/.config/nvim/"$(basename "$item")"
done
```

`ln -sfn`, nicht `ln -sf` — ohne `-n` landet der Link *in* einem existierenden Verzeichnis.

## Neovim

Braucht **≥ 0.11** (PPA `neovim-ppa/unstable`, macht das Setup-Skript).
Externe Tools: `ripgrep`, `fd`, `xclip`, `build-essential`, `unzip`, `curl`, `wget`.

```vim
:Lazy restore      " Versionen aus lazy-lock.json
:TSUpdate          " Treesitter-Parser
:MasonToolsInstall " Formatter (stylua)
:ConformInfo       " welcher Formatter greift hier
```

Wichtige Keys: `<leader>m` formatieren · `<leader>p` einfügen ohne Clipboard-Verlust ·
`<leader>x` löschen ohne Clipboard · `:RenderMarkdown toggle`

## Copy & Paste

| Wo | Kopieren | Einfügen |
|---|---|---|
| Neovim | `y` | `p` |
| tmux, Tastatur | `Ctrl-a` `[` → `?`suchen → `v` → `$` → `y` | `Ctrl-a` `Ctrl-v` |
| tmux, Maus | ziehen, loslassen kopiert | `Ctrl-a` `Ctrl-v` |
| Terminal | `Ctrl+Shift+C` | `Ctrl+Shift+V` |

Im Copy-Mode `v` + `$` benutzen, nicht `V` — `V` nimmt den Shell-Prompt mit.
Ziel ist Neovim? Dort `p` statt `Ctrl-a` `Ctrl-v`.

Beim Markieren mit der Maus über Split-Grenzen hinweg: vorher `Ctrl-a` `z` (Pane zoomen).

## tmux-Kürzel

Prefix ist `Ctrl-a`.

| | |
|---|---|
| `r` | Config neu laden |
| `%` / `"` | Split nebeneinander / untereinander |
| `z` | Pane zoomen |
| `q` | Pane-Nummern anzeigen (Ziffer drücken = hinspringen) |
| `{` / `}` | Panes tauschen |
| `n` / `p` / `1`–`9` / `l` | Window wechseln |
| `[` | Copy-Mode |

In Programmen mit alternate screen (claude, vim, less) gibt es keinen tmux-Scrollback —
dort mit dem Mausrad in der Anwendung scrollen.

## Python / pyenv

Global **3.13.13**, daneben 3.10.4 für Altprojekte (`dev/schafkopf/python`).

```bash
pyenv versions
pyenv global 3.13.13
pyenv local 3.10.4          # pinnt das aktuelle Projekt
```

## Struktur

```
setup/          setup-ubuntu.sh, backup.sh, PLAN.md, rsync-excludes.txt
appearance/     themes.conf, install-appearance.sh (GTK/Icons/Cursor/Fonts/Extensions)
nvim/           init.lua, lazy-lock.json, lua/{core,config,mymason}
zsh/            .zshrc
tmux/           .tmux.conf
terminator/     config
vm/             VM-Kram
clean_snap.sh   alte Snap-Revisionen aufräumen
```
