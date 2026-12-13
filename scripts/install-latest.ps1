& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'

    $Repository = 'Lairon1/POSPilot'

    function Get-LatestRelease {
        $api = "https://api.github.com/repos/$Repository/releases/latest"
        $release = Invoke-RestMethod -Uri $api -Headers @{ 'User-Agent' = 'POSPilot-installer' }
        if ($release.tag_name -notmatch '^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$') {
            throw "Unexpected release tag: $($release.tag_name)."
        }
        $release
    }

    function Get-ReleaseMsi([object]$Release, [string]$Destination) {
        $version = $Release.tag_name.Substring(1)
        $asset = "POSPilot-$version-x64.msi"
        $msi = $Release.assets | Where-Object name -EQ $asset | Select-Object -First 1
        $sum = $Release.assets | Where-Object name -EQ "$asset.sha256" | Select-Object -First 1
        if (-not $msi -or -not $sum) { throw "Release $($Release.tag_name) has no $asset (or its .sha256)." }

        $path = Join-Path $Destination $asset
        Invoke-WebRequest -Uri $msi.browser_download_url -OutFile $path -UseBasicParsing
        $raw = (Invoke-WebRequest -Uri $sum.browser_download_url -UseBasicParsing).Content
        if ($raw -is [byte[]]) { $raw = [Text.Encoding]::ASCII.GetString($raw) }
        $expected = ($raw.Trim() -split '\s+')[0].ToUpperInvariant()
        if ($expected -notmatch '^[0-9A-F]{64}$') { throw "Release checksum for $asset is invalid." }

        $actual = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        if ($actual -ne $expected) { throw "Checksum mismatch for $asset." }
        $path
    }

    function Get-InstallDirectory {
        $entry = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\POSPilot' -Name InstallDir -ErrorAction SilentlyContinue
        if ($entry) { return [string]$entry.InstallDir }
        $null
    }

    function Get-InstalledVersion([string]$Directory) {
        $cli = Join-Path $Directory 'pospilot-cli.exe'
        if (-not (Test-Path -LiteralPath $cli)) { return $null }
        $output = (& $cli --version 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $output -notmatch '^pospilot-cli ([0-9]+\.[0-9]+\.[0-9]+)$') { return $null }
        [version]$Matches[1]
    }

    function Start-InstalledApp([string]$Directory) {
        $gui = Join-Path $Directory 'pospilot.exe'
        if (-not (Test-Path -LiteralPath $gui)) { throw "POSPilot is missing from $Directory." }
        Start-Process -FilePath $gui
    }

    $release = Get-LatestRelease
    $releaseVersion = [version]$release.tag_name.Substring(1)
    $installDir = Get-InstallDirectory
    if ($installDir) {
        $installedVersion = Get-InstalledVersion $installDir
        if ($installedVersion -and $installedVersion -ge $releaseVersion) {
            Start-InstalledApp $installDir
            return
        }
    }

    $work = Join-Path ([IO.Path]::GetTempPath()) ("pospilot-install-" + [Guid]::NewGuid().ToString('N'))
    try {
        New-Item -ItemType Directory -Path $work | Out-Null
        $msi = Get-ReleaseMsi $release $work
        $process = Start-Process -FilePath 'msiexec.exe' -WindowStyle Hidden `
            -ArgumentList '/i', "`"$msi`"", '/qn', '/norestart' -Verb RunAs -Wait -PassThru
        if ($process.ExitCode -notin 0, 3010) { throw "Silent MSI installation failed with exit code $($process.ExitCode)." }

        if ($process.ExitCode -eq 3010) { Write-Warning 'Windows must restart to finish installing POSPilot.' }
        $installDir = Get-InstallDirectory
        if (-not $installDir) { throw 'The MSI did not register the POSPilot install directory.' }
        Start-InstalledApp $installDir
    } finally {
        if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
    }
}
