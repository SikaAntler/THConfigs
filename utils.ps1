# Add the following command to $PROFILE
# Invoke-Expression -Command ". $HOME/THConfigs/utils.ps1"

$env:XDG_CONFIG_HOME = "$HOME\.config"

Set-PSReadLineOption -EditMode Emacs

# aliases
function actv
{
    . .venv\Scripts\activate
}

function cd2
{
    Set-Location ..\..\
}

function cd3
{
    Set-Location ..\..\..\
}

function Enter-MSVCEnvironment
{
    $vswhere = Join-Path ${env:PROGRAMFILES(X86)} "Microsoft Visual Studio\Installer\vswhere.exe"
    if (-not (Test-Path -LiteralPath $vswhere -PathType Leaf))
    {
        throw "未找到 vswhere.exe: $vswhere"
    }
    Write-Host $vswhere

    $component = "Microsoft.VisualStudio.Component.VC.Tools.x86.x64"
    $vsPath = & $vswhere -latest -products '*' -requires $component -property installationPath

    if ($LASTEXITCODE -ne 0)
    {
        throw "vswhere.exe 查询失败，退出码为 $LASTEXITCODE。"
    }

    if (-not $vsPath)
    {
        throw "未找到包含 MSVC x64 工具链的 Visual Studio 或 Build Tools。"
    }

    $devShell = Join-Path $vsPath "Common7\Tools\Launch-VsDevShell.ps1"
    & $devShell -Arch amd64 -HostArch amd64 -SkipAutomaticLocation
}

function ls
{
    eza --icons
}

function l
{
    eza --icons --sort Name
}

function la
{
    eza --icons --sort Name --all
}

function ll
{
    eza --icons --sort Name --all --long
}

function lr
{
    param($Pattern)
    eza --sort Name --all --long | rg -i $Pattern
}

function lg
{
    lazygit
}

function np
{
    nvim $PROFILE
}

function wsi
{
    wezterm cli spawn --domain-name SSH:imager
}

# fzf
if (Get-Module -ListAvailable -Name "PSFzf" -ErrorAction SilentlyContinue)
{
    Set-PsFzfOption -PSReadlineChordProvider "Ctrl+t" -PSReadlineChordReverseHistory "Ctrl+r"
}

# starship
if (Get-Command "starship" -ErrorAction SilentlyContinue -CommandType Application)
{
    $env:STARSHIP_CONFIG = "$HOME\THConfigs\starship.toml"
    Invoke-Expression(&starship init powershell)
}

# yazi
$env:YAZI_CONFIG_HOME = "$HOME\THConfigs\yazi"
$env:YAZI_FILE_ONE = "$HOME\scoop\apps\git\current\usr\bin\file.exe"
function y
{
    $tmp = [System.IO.Path]::GetTempFileName()
    yazi $args --cwd-file="$tmp"
    $cwd = Get-Content -Path $tmp
    if (-not [String]::IsNullOrEmpty($cwd) -and $cwd -ne $PWD.Path)
    {
        Set-Location -LiteralPath $cwd
    }
    Remove-Item -Path $tmp
}

# zoxide
if (Get-Command zoxide -ErrorAction SilentlyContinue -CommandType Application)
{
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}
