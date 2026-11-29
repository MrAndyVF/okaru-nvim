#Requires -Version 5.1
<#
.SYNOPSIS
  okaru-nvim: instalador para Windows (Neovim + LazyVim con la identidad de OKARU).
.EXAMPLE
  irm https://raw.githubusercontent.com/MrAndyVF/okaru-nvim/main/install.ps1 | iex
.EXAMPLE
  & ([scriptblock]::Create((irm https://raw.githubusercontent.com/MrAndyVF/okaru-nvim/main/install.ps1))) -Yes
#>
# Los parámetros se usan dentro de las funciones del script; el analizador no lo ve.
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '')]
[CmdletBinding()]
param(
  [switch]$Yes,
  [switch]$NoDeps,
  [switch]$NoFont,
  [switch]$NoCompiler,
  [switch]$NoSync,
  [switch]$Okaru,
  [string]$Source
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$RepoUrl = 'https://github.com/MrAndyVF/okaru-nvim.git'
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
# Lo que se copia a la carpeta de Neovim (el resto del repo es del instalador y del CI).
$ConfigItems = @('init.lua', 'lazyvim.json', 'lua', 'colors')
$Es = (Get-Culture).TwoLetterISOLanguageName -eq 'es'

function T([string]$es, [string]$en) { if ($Es) { $es } else { $en } }
function Say([string]$msg) { Write-Host ":: $msg" -ForegroundColor Cyan }
function Warn([string]$msg) { Write-Warning $msg }

function Confirm-Step([string]$question) {
  if ($Yes -or -not [Environment]::UserInteractive) { return $true }
  $answer = Read-Host "$question [S/n]"
  return ([string]::IsNullOrWhiteSpace($answer) -or $answer -match '^[sSyY]')
}

function Sync-SessionPath {
  # Agrega lo que los instaladores dejaron en el PATH de máquina y de usuario sin perder lo de esta sesión.
  $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
  $user = [Environment]::GetEnvironmentVariable('Path', 'User')
  $entries = "$env:Path;$machine;$user" -split ';' | Where-Object { $_ } | Select-Object -Unique
  $env:Path = $entries -join ';'
}

function Test-Command([string]$name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }

# Windows PowerShell 5.1 convierte la salida de error de un programa en un error fatal con 'Stop':
# los programas externos (nvim, git, winget, npm) se ejecutan con 'Continue' y se mira su código de salida.
function Invoke-Native([string]$exe, [string[]]$arguments, [switch]$Quiet) {
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    if ($Quiet) { & $exe @arguments *> $null } else { & $exe @arguments 2>&1 | ForEach-Object { "$_" } | Out-Host }
  }
  finally { $ErrorActionPreference = $previous }
  return $LASTEXITCODE
}

function Install-WingetPackage([string]$id, [string[]]$extra = @()) {
  if ((Invoke-Native winget @('list', '--id', $id, '--exact', '--accept-source-agreements', '--disable-interactivity') -Quiet) -eq 0) { return }
  Say "$(T 'Instalando' 'Installing') $id"
  $wingetArgs = @('install', '--id', $id, '--exact', '--source', 'winget', '--silent',
    '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity') + $extra
  $code = Invoke-Native winget $wingetArgs
  if ($code -ne 0) { throw "winget $id ($code)" }
}

function Install-Prerequisite {
  if (-not (Test-Command winget)) {
    throw (T 'Falta winget (App Installer de Microsoft Store).' 'winget is missing (App Installer from the Microsoft Store).')
  }
  foreach ($id in @('Neovim.Neovim', 'Git.Git', 'BurntSushi.ripgrep.MSVC', 'sharkdp.fd',
      'JesseDuffield.lazygit', 'OpenJS.NodeJS.LTS')) {
    Install-WingetPackage $id
  }
  if (-not $NoFont) { Install-WingetPackage 'DEVCOM.JetBrainsMonoNerdFont' }
  # Tree-sitter compila los analizadores de sintaxis con el compilador de C de Visual Studio.
  if (-not $NoCompiler -and -not (Test-Command cl)) {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    $hasTools = (Test-Path $vswhere) -and (& $vswhere -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath)
    if (-not $hasTools -and (Confirm-Step (T 'Instalar Visual Studio Build Tools (compilador de C, unos GB)?' 'Install Visual Studio Build Tools (C compiler, a few GB)?'))) {
      Install-WingetPackage 'Microsoft.VisualStudio.2022.BuildTools' @('--override',
        '--wait --quiet --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended')
    }
  }
  Sync-SessionPath
  if (-not (Test-Command tree-sitter)) {
    Say (T 'Instalando tree-sitter-cli con npm' 'Installing tree-sitter-cli with npm')
    if ((Invoke-Native npm @('install', '--global', 'tree-sitter-cli')) -ne 0) { Warn 'npm install -g tree-sitter-cli' }
    Sync-SessionPath
  }
}

$Config = Join-Path $env:LOCALAPPDATA 'nvim'
# Config, plugins/datos/estado (nvim-data) y caché: todo se aparta para que la instalación quede limpia.
$NvimDirs = @($Config, (Join-Path $env:LOCALAPPDATA 'nvim-data'), (Join-Path ([IO.Path]::GetTempPath()) 'nvim'))

function Backup-Existing {
  $found = @($NvimDirs | Where-Object { Test-Path $_ })
  if ($found.Count -eq 0) { return }
  Say (T "Ya hay una configuración de Neovim; se aparta con el sufijo .bak-${Stamp}:" "An existing Neovim setup will be moved aside with the .bak-$Stamp suffix:")
  $found | ForEach-Object { Write-Host "   $_" }
  if (-not (Confirm-Step (T '¿Continuar?' 'Continue?'))) { throw (T 'cancelado' 'cancelled') }
  foreach ($dir in $found) { Move-Item -LiteralPath $dir -Destination "$dir.bak-$Stamp" }
}

function Install-Config {
  $src = $Source
  $tmp = $null
  try {
    if (-not $src) {
      if (-not (Test-Command git)) { throw (T 'Falta git.' 'git is missing.') }
      $tmp = Join-Path ([IO.Path]::GetTempPath()) "okaru-nvim-$Stamp"
      $code = Invoke-Native git @('clone', '--depth', '1', '--quiet', $RepoUrl, $tmp)
      if ($code -ne 0) { throw "git clone ($code)" }
      $src = $tmp
    }
    foreach ($item in $ConfigItems) {
      if (-not (Test-Path (Join-Path $src $item))) {
        throw "${src}: $(T 'no es una copia de okaru-nvim' 'not an okaru-nvim checkout') ($item)"
      }
    }
    New-Item -ItemType Directory -Force -Path $Config | Out-Null
    foreach ($item in $ConfigItems) { Copy-Item -Recurse -Force (Join-Path $src $item) $Config }
    if ($Okaru) {
      New-Item -ItemType File -Force -Path (Join-Path $Config '.okaru') | Out-Null
      Say '郁'
    }
  }
  finally {
    if ($tmp -and (Test-Path $tmp)) { Remove-Item -Recurse -Force $tmp }
  }
}

Say 'okaru-nvim'
if (-not $NoDeps) { Install-Prerequisite } else { Sync-SessionPath }
if (-not (Test-Command nvim)) { throw (T 'No se encontró nvim.' 'nvim not found.') }
Backup-Existing
Install-Config
if (-not $NoSync) {
  Say (T 'Descargando plugins (puede tardar un par de minutos)' 'Downloading plugins (this can take a couple of minutes)')
  if ((Invoke-Native nvim @('--headless', '+Lazy! sync', '+qa') -Quiet) -ne 0) { Warn (T 'Lazy no terminó; se completa al abrir nvim.' 'Lazy did not finish; it completes when nvim starts.') }
}
Say (T 'Listo. Abre nvim; los servidores de lenguaje se instalan al abrir el primer archivo.' 'Done. Open nvim; language servers install when you open the first file.')
if (-not $NoFont) { Say (T 'Usa «JetBrainsMono Nerd Font» en tu terminal para ver los iconos.' 'Set «JetBrainsMono Nerd Font» in your terminal to see the icons.') }
