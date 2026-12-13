$ErrorActionPreference = 'Stop'
$source = Join-Path (Split-Path $PSScriptRoot -Parent) 'install-latest.ps1'
$text = Get-Content -LiteralPath $source -Raw
$tokens = $null
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseInput($text, [ref]$tokens, [ref]$errors)
if ($errors) { throw 'Latest installer syntax is invalid' }

$releaseFunction = $ast.Find({ param($node)
    $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Get-LatestRelease'
}, $true)
$msiFunction = $ast.Find({ param($node)
    $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Get-ReleaseMsi'
}, $true)
if (-not $releaseFunction -or -not $msiFunction) { throw 'Latest installer release functions are missing' }
. ([ScriptBlock]::Create($releaseFunction.Extent.Text))
. ([ScriptBlock]::Create($msiFunction.Extent.Text))

$Repository = 'Lairon1/POSPilot'
$script:requests = [Collections.Generic.List[string]]::new()
$script:hash = 'A' * 64
$script:msiUrl = 'https://github.com/Lairon1/POSPilot/releases/download/v0.41.6/POSPilot-0.41.6-x64.msi'
$script:checksumUrl = $script:msiUrl + '.sha256'
$script:release = [pscustomobject]@{
    tag_name = 'v0.41.6'
    assets = @(
        [pscustomobject]@{ name = 'POSPilot-0.41.6-x64.msi'; browser_download_url = $script:msiUrl },
        [pscustomobject]@{ name = 'POSPilot-0.41.6-x64.msi.sha256'; browser_download_url = $script:checksumUrl }
    )
}

function Invoke-RestMethod { param($Uri, $Headers)
    if ($Uri -cne 'https://api.github.com/repos/Lairon1/POSPilot/releases/latest') { throw "Unexpected release route: $Uri" }
    $script:requests.Add($Uri)
    $script:release
}
function Invoke-WebRequest { param($Uri, $OutFile, [switch]$UseBasicParsing)
    $script:requests.Add($Uri)
    if ($OutFile) {
        if ($Uri -cne $script:msiUrl) { throw 'MSI download used a different release asset' }
        return
    }
    if ($Uri -cne $script:checksumUrl) { throw 'MSI checksum used a different release asset' }
    [pscustomobject]@{ Content = (('a' * 64) + '  POSPilot-0.41.6-x64.msi') }
}
function Get-FileHash { param($LiteralPath, $Algorithm) [pscustomobject]@{ Hash = $script:hash } }

$release = Get-LatestRelease
if ($release.tag_name -cne 'v0.41.6' -or $script:requests.Count -ne 1) { throw 'Latest release lookup failed' }

$script:requests.Clear()
$path = Get-ReleaseMsi $release (Join-Path $env:TEMP 'pospilot-msi-never-written')
if ($script:requests.Count -ne 2 -or $path -notlike '*POSPilot-0.41.6-x64.msi') { throw 'MSI and checksum were not downloaded together' }

$script:hash = 'B' * 64
$script:requests.Clear()
$rejected = $false
try { $null = Get-ReleaseMsi $release (Join-Path $env:TEMP 'pospilot-msi-never-written') }
catch { if ($_.Exception.Message -notlike 'Checksum mismatch*') { throw }; $rejected = $true }
if (-not $rejected) { throw 'An MSI with a bad checksum was accepted' }

$finally = $ast.Find({ param($node)
    $node -is [System.Management.Automation.Language.TryStatementAst] -and $node.Finally -ne $null
}, $true)
if (-not $finally -or $finally.Finally.Extent.Text -notmatch 'Remove-Item') { throw 'Temporary MSI files are not cleaned up' }
if ($text -notmatch "'/qn'" -or $text -notmatch '-Verb RunAs' -or $text -notmatch 'Start-InstalledApp') {
    throw 'Silent install, elevation, or application launch is missing'
}

Write-Output 'PASS: latest MSI discovery, paired checksum verification, silent elevated install, app launch and temp cleanup'
