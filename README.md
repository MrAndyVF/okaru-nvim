# okaru-nvim

**English** · [Español](#español)

Neovim with [LazyVim](https://www.lazyvim.org), dressed in the look of [OKARU](https://github.com/MrAndyVF/okaru)
(郁): the `okaru` color scheme (dark and light, following your terminal), square borders everywhere, smooth
animations and a start screen with your system's logo. It works on its own on Linux, macOS and Windows; inside
OKARU, the shell's `neovim` template recolors it live with your palette.

- Search files and text, file explorer, completion, diagnostics, formatting and git (lazygit) out of the box.
- Languages: C/C++ (clangd), Python, TypeScript/JavaScript, Lua, Bash, JSON, TOML, Markdown and git files.
  Language servers install themselves with Mason the first time you open a file.
- Editing helpers: rename with preview, surround, and `#rrggbb` colors painted in the code.

## Install

If Neovim was already set up, everything it uses (config, plugins, data, state and cache) is moved aside with a
`.bak-<date>` suffix and the install starts clean, so leftovers can't cause errors. Nothing is deleted.

**Linux and macOS** (Arch, Debian/Ubuntu, Fedora; macOS needs [Homebrew](https://brew.sh)):

```sh
curl -fsSL https://raw.githubusercontent.com/MrAndyVF/okaru-nvim/main/install.sh | bash
```

**Windows** (PowerShell, needs `winget`):

```powershell
irm https://raw.githubusercontent.com/MrAndyVF/okaru-nvim/main/install.ps1 | iex
```

It installs Neovim, git, ripgrep, fd, lazygit, Node.js, the Tree-sitter CLI, a C compiler for syntax parsers and
JetBrainsMono Nerd Font. Set that font in your terminal to see the icons. Options: `--yes`, `--no-deps`,
`--no-font`, `--no-sync`, `--source DIR` (Windows: `-Yes`, `-NoDeps`, `-NoFont`, `-NoCompiler`, `-NoSync`,
`-Source DIR`; to pass them use `& ([scriptblock]::Create((irm <url>))) -Yes`).

Binaries that don't come from your package manager (Neovim on older distros, lazygit, Tree-sitter, the font) are
downloaded over HTTPS from their GitHub releases and checked against the published SHA-256 before installing.

## Credits

[LazyVim](https://github.com/LazyVim/LazyVim) and its plugins. The Apple logo is drawn from
[simple-icons](https://simpleicons.org) (CC0); Apple and Windows logos are trademarks of their owners. MIT license.

---

## Español

Neovim con [LazyVim](https://www.lazyvim.org) y la identidad de [OKARU](https://github.com/MrAndyVF/okaru) (郁): el
tema `okaru` (oscuro y claro, según tu terminal), bordes cuadrados en todo, animaciones suaves y una portada con el
logo de tu sistema. Funciona solo en Linux, macOS y Windows; dentro de OKARU, la plantilla `neovim` de la shell lo
recolorea en vivo con tu paleta.

- Buscar archivos y texto, explorador, autocompletado, diagnósticos, formateo y git (lazygit) desde el principio.
- Lenguajes: C/C++ (clangd), Python, TypeScript/JavaScript, Lua, Bash, JSON, TOML, Markdown y archivos de git.
  Los servidores de lenguaje se instalan solos con Mason la primera vez que abres un archivo.
- Ayudas de edición: renombrar con vista previa, rodear texto y colores `#rrggbb` pintados en el código.

## Instalación

Si ya tenías Neovim configurado, todo lo que usa (config, plugins, datos, estado y caché) se aparta con el sufijo
`.bak-<fecha>` y la instalación empieza limpia, para que nada viejo cause errores. No se borra nada.

**Linux y macOS** (Arch, Debian/Ubuntu, Fedora; macOS necesita [Homebrew](https://brew.sh)):

```sh
curl -fsSL https://raw.githubusercontent.com/MrAndyVF/okaru-nvim/main/install.sh | bash
```

**Windows** (PowerShell, necesita `winget`):

```powershell
irm https://raw.githubusercontent.com/MrAndyVF/okaru-nvim/main/install.ps1 | iex
```

Instala Neovim, git, ripgrep, fd, lazygit, Node.js, la CLI de Tree-sitter, un compilador de C para los analizadores
de sintaxis y JetBrainsMono Nerd Font. Pon esa fuente en tu terminal para ver los iconos. Opciones: `--yes`,
`--no-deps`, `--no-font`, `--no-sync`, `--source DIR` (Windows: `-Yes`, `-NoDeps`, `-NoFont`, `-NoCompiler`,
`-NoSync`, `-Source DIR`; para pasarlas usa `& ([scriptblock]::Create((irm <url>))) -Yes`).

Lo que no viene de tu gestor de paquetes (Neovim en distros viejas, lazygit, Tree-sitter, la fuente) se descarga por
HTTPS de sus releases en GitHub y se comprueba con el SHA-256 publicado antes de instalarlo.

## Créditos

[LazyVim](https://github.com/LazyVim/LazyVim) y sus plugins. La manzana se dibujó a partir de
[simple-icons](https://simpleicons.org) (CC0); los logos de Apple y Windows son marcas de sus dueños. Licencia MIT.
