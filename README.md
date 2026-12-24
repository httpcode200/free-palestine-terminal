<h1 align="center">free palestine terminal</h1>

<p align="center">fastfetch + Konsole + fish</p>

<p align="center"><img src="screenshots/dark.png" alt="dark"></p>

<p align="center"><sub>Konsole 26.12, MesloLGS Nerd Font Mono 10pt, 152x42. Fake system info.</sub></p>

<details>
<summary>Light</summary>
<p align="center"><img src="screenshots/light.png" alt="light"></p>
</details>

| | |
|---|---|
| Fetch | [fastfetch](https://github.com/fastfetch-cli/fastfetch), only when a terminal opens |
| Terminal | [Konsole](https://konsole.kde.org/), color scheme + profile |
| Shell | [fish](https://fishshell.com/), prompt + syntax colors |
| Font | MesloLGS Nerd Font Mono |
| Dark | `#0e1912` `#fcebcc` `#46a86d` `#df3611` |
| Light | `#fcebcc` `#000000` `#205933` `#df3611` |

## Install

You need [fastfetch](https://github.com/fastfetch-cli/fastfetch#installation) 2.49 or newer and the Meslo [Nerd Font](https://www.nerdfonts.com/font-downloads). Missing one of them? See [Install with dependencies](#install-with-dependencies).

```bash
git clone --depth 1 https://github.com/httpcode200/free-palestine-terminal
bash free-palestine-terminal/install.sh
```

Options:

```
--light              cream background
--caption "- btw -"  text under the logo (default: your distro)
--only-fastfetch     skip Konsole and fish
```

> [!NOTE]
> Your fastfetch config, fish prompt and default Konsole profile get replaced. Backups are made first, `bash free-palestine-terminal/uninstall.sh` restores them.

<details>
<summary>Manual install</summary>

| Copy | To |
|---|---|
| `fastfetch/dark.jsonc` | `~/.config/fastfetch/config.jsonc` |
| `fastfetch/dark-small.jsonc` | `~/.config/fastfetch/small.jsonc` |
| `konsole/FreePalestine-dark.*` | `~/.local/share/konsole/` |
| `fish/colors-dark.fish` | `~/.config/fish/conf.d/` |
| `fish/prompt-dark.fish` | `~/.config/fish/functions/fish_prompt.fish` |
| `fish/fastfetch.fish` | `~/.config/fish/functions/` |

Then pick the profile in Konsole: Settings > Manage Profiles.

</details>

## Install with dependencies

Installs fastfetch, the font and the theme. Pick your distro and paste the whole block.

Arch, CachyOS, EndeavourOS:

```bash
sudo pacman -S --needed git fastfetch ttf-meslo-nerd && \
git clone --depth 1 https://github.com/httpcode200/free-palestine-terminal && \
bash free-palestine-terminal/install.sh
```

Fedora:

```bash
sudo dnf install -y git curl xz fontconfig fastfetch && \
mkdir -p ~/.local/share/fonts/Meslo && \
curl -fL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Meslo.tar.xz | tar -xJ -C ~/.local/share/fonts/Meslo && \
fc-cache -f && \
git clone --depth 1 https://github.com/httpcode200/free-palestine-terminal && \
bash free-palestine-terminal/install.sh
```

openSUSE Tumbleweed:

```bash
sudo zypper install -y git curl xz fontconfig fastfetch && \
mkdir -p ~/.local/share/fonts/Meslo && \
curl -fL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Meslo.tar.xz | tar -xJ -C ~/.local/share/fonts/Meslo && \
fc-cache -f && \
git clone --depth 1 https://github.com/httpcode200/free-palestine-terminal && \
bash free-palestine-terminal/install.sh
```

Debian, Ubuntu, Mint (64-bit Intel/AMD). This takes fastfetch from its own releases, the one in Debian 13 is too old:

```bash
sudo apt install -y git curl xz-utils fontconfig && \
curl -fLo /tmp/fastfetch.deb https://github.com/fastfetch-cli/fastfetch/releases/latest/download/fastfetch-linux-amd64.deb && \
sudo apt install -y /tmp/fastfetch.deb && \
mkdir -p ~/.local/share/fonts/Meslo && \
curl -fL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Meslo.tar.xz | tar -xJ -C ~/.local/share/fonts/Meslo && \
fc-cache -f && \
git clone --depth 1 https://github.com/httpcode200/free-palestine-terminal && \
bash free-palestine-terminal/install.sh
```

I only have CachyOS here, so the rest are untested. If one breaks, open an issue.

## Notes

- Needs 150x40. Below that, fish falls back to a plain list (`small.jsonc`).
- The bird and the map use the kitty graphics protocol. Only tested in Konsole.
- bash/zsh: put `fastfetch` at the end of your rc file. No fallback for small windows there.
- It shows your username, hostname and local IP. Mind your screenshots.

## Credits

- Map outline: [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors (ODbL), [geoBoundaries](https://www.geoboundaries.org/) (CC BY 4.0)

[GPL-3.0-or-later](LICENSE), pictures not included.
