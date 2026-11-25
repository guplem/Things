<#
.SYNOPSIS
Installs or updates the `things` command-line program on Windows, for the current user only.

.DESCRIPTION
Downloads one release binary and checksums.txt, verifies the SHA-256 checksum, and only then
moves the binary into the install folder. It needs no administrator rights. It adds the install
folder to the user PATH when the folder is not on it.

  irm https://raw.githubusercontent.com/guplem/Things/main/packages/things_cli/install.ps1 | iex

To pass options, run the downloaded script as a script block:

  & ([scriptblock]::Create((irm https://raw.githubusercontent.com/guplem/Things/main/packages/things_cli/install.ps1))) -Version 2026.1125.12

.PARAMETER Version
A release version (2026.1125.12 or cli-v2026.1125.12). Default: $env:THINGS_VERSION, then the newest release.

.PARAMETER Repo
The GitHub repository that publishes the releases. Default: $env:THINGS_REPO, then guplem/Things.

.PARAMETER InstallDir
The install folder. Default: $env:THINGS_INSTALL_DIR, then %LOCALAPPDATA%\Programs\things.

.PARAMETER BaseUrl
A folder URL that holds the binaries and checksums.txt, instead of GitHub (CI smoke test). Default: $env:THINGS_BASE_URL.
#>
[CmdletBinding()]
param(
    [string]$Version = $env:THINGS_VERSION,
    [string]$Repo = $env:THINGS_REPO,
    [string]$InstallDir = $env:THINGS_INSTALL_DIR,
    [string]$BaseUrl = $env:THINGS_BASE_URL
)

# The body runs in a function: with `irm | iex`, the script runs in the person's own session, and the
# settings below (strict mode, error and progress preferences) must not stay in that session afterwards.
function Install-Thing {
    param(
        [string]$Version,
        [string]$Repo,
        [string]$InstallDir,
        [string]$BaseUrl
    )

    Set-StrictMode -Version 2.0
    $ErrorActionPreference = 'Stop'
    # The progress bar of Invoke-WebRequest makes downloads many times slower on Windows PowerShell 5.1.
    $ProgressPreference = 'SilentlyContinue'

    function Exit-Install([string]$Message) {
        # Throw instead of exit: with `irm | iex`, exit would close the person's PowerShell window.
        # Run as a file (pwsh -File install.ps1), the uncaught error still ends the script with a non-zero exit code.
        throw "things install: $Message"
    }

    # PowerShell 6+ sets $IsWindows; Windows PowerShell 5.1 runs only on Windows and does not define it.
    if ((Test-Path variable:IsWindows) -and -not $IsWindows) {
        Exit-Install 'this script is for Windows. On Linux and macOS, use install.sh.'
    }

    if (-not $Repo) { $Repo = 'guplem/Things' }
    if (-not $InstallDir) { $InstallDir = Join-Path $env:LOCALAPPDATA 'Programs\things' }
    $Version = if ($Version) { $Version -replace '^cli-v', '' } else { '' }
    $tag = if ($Version) { "cli-v$Version" } else { '' }

    # A 32-bit PowerShell on a 64-bit Windows reports x86 here and the real architecture in PROCESSOR_ARCHITEW6432.
    $arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
    switch ($arch) {
        'AMD64' { }
        # Windows 11 on ARM runs x64 programs through its built-in emulation.
        'ARM64' { Write-Host 'Windows on ARM: installing the x64 binary, which Windows runs through emulation.' }
        default { Exit-Install "no release binary for the architecture $arch." }
    }
    $asset = 'things-windows-x64.exe'

    # Windows PowerShell 5.1 can default to TLS 1.0, which GitHub refuses.
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $workDir = Join-Path ([IO.Path]::GetTempPath()) ("things-install-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $workDir | Out-Null

    function Get-WithWebRequest {
        if ($BaseUrl) {
            $url = $BaseUrl.TrimEnd('/')
        } elseif ($tag) {
            $url = "https://github.com/$Repo/releases/download/$tag"
        } else {
            $url = "https://github.com/$Repo/releases/latest/download"
        }
        try {
            Invoke-WebRequest -UseBasicParsing -Uri "$url/$asset" -OutFile (Join-Path $workDir $asset)
            Invoke-WebRequest -UseBasicParsing -Uri "$url/checksums.txt" -OutFile (Join-Path $workDir 'checksums.txt')
            return $true
        } catch {
            Write-Host "The download failed: $($_.Exception.Message)"
            return $false
        }
    }

    # A private repository answers 404 to an anonymous download, so try the GitHub CLI with the person's own login.
    function Get-WithGh {
        if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { return $false }
        & gh auth status *> $null
        if ($LASTEXITCODE -ne 0) { return $false }
        $ghArgs = @('release', 'download')
        # With no tag, gh downloads the latest release.
        if ($tag) { $ghArgs += $tag }
        $ghArgs += @('--repo', $Repo, '--pattern', $asset, '--pattern', 'checksums.txt', '--dir', $workDir, '--clobber')
        & gh @ghArgs
        return ($LASTEXITCODE -eq 0)
    }

    try {
        $versionText = if ($Version) { $Version } else { '(newest)' }
        $sourceText = if ($BaseUrl) { $BaseUrl } else { $Repo }
        Write-Host "Downloading $asset $versionText from $sourceText..."
        if (-not (Get-WithWebRequest)) {
            if ($BaseUrl) { Exit-Install "the download from $BaseUrl failed." }
            Write-Host 'Trying the GitHub CLI (gh), for a private repository...'
            Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $workDir $asset), (Join-Path $workDir 'checksums.txt')
            if (-not (Get-WithGh)) {
                Exit-Install "the download failed. Check the version and the repository ($Repo). If the repository is private, install the GitHub CLI (https://cli.github.com) and run 'gh auth login', then run this script again."
            }
        }

        $expected = $null
        foreach ($line in Get-Content (Join-Path $workDir 'checksums.txt')) {
            $parts = $line.Trim() -split '\s+', 2
            if ($parts.Count -eq 2 -and $parts[1].TrimStart('*') -eq $asset) { $expected = $parts[0] }
        }
        if (-not $expected) { Exit-Install "checksums.txt has no line for $asset." }
        $actual = (Get-FileHash -Algorithm SHA256 -Path (Join-Path $workDir $asset)).Hash
        # -ne on strings ignores case, so the upper-case hash of Get-FileHash matches the lower-case hash of checksums.txt.
        if ($actual -ne $expected) {
            Exit-Install "the checksum of $asset does not match (expected $expected, got $actual). Nothing was installed."
        }

        New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
        $target = Join-Path $InstallDir 'things.exe'
        try {
            Move-Item -Force -Path (Join-Path $workDir $asset) -Destination $target
        } catch {
            Exit-Install "could not replace $target. Close every running 'things' and run this script again."
        }
        $installed = & $target --version
        Write-Host "Installed $installed"
        Write-Host "Location: $target"

        # Read the stored user PATH without expanding %VARIABLES%, and write it back with the same kind, so other entries stay as they are.
        $envKey = Get-Item -Path 'HKCU:\Environment'
        $userPath = $envKey.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
        $entries = @($userPath -split ';' | Where-Object { $_ })
        $onUserPath = $entries | Where-Object { [Environment]::ExpandEnvironmentVariables($_).TrimEnd('\') -ieq $InstallDir.TrimEnd('\') }
        if (-not $onUserPath) {
            $newPath = (@($entries) + $InstallDir) -join ';'
            Set-ItemProperty -Path 'HKCU:\Environment' -Name 'Path' -Value $newPath -Type ExpandString
            # SetEnvironmentVariable tells open programs (like Explorer) that the environment changed, so new terminals see the new PATH.
            [Environment]::SetEnvironmentVariable('THINGS_INSTALL_REFRESH', '1', 'User')
            [Environment]::SetEnvironmentVariable('THINGS_INSTALL_REFRESH', $null, 'User')
            Write-Host ''
            Write-Host "Added $InstallDir to your user PATH. Open a new terminal to use 'things'."
        }
        if (-not (($env:Path -split ';') | Where-Object { $_.TrimEnd('\') -ieq $InstallDir.TrimEnd('\') })) {
            $env:Path = "$env:Path;$InstallDir"
        }
    } finally {
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $workDir
    }
}

Install-Thing -Version $Version -Repo $Repo -InstallDir $InstallDir -BaseUrl $BaseUrl
