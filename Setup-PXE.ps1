# PXE Boot Kit - setup script
# What it does (and ONLY this):
#   1. Makes a folder called PXE on your Desktop
#   2. Downloads the netboot.xyz UEFI boot file into it
#   3. Saves your computer's IP address(es) to a text file in that folder
#   4. Opens the Tiny PXE Server download page in your browser
#   5. Opens the PXE folder
# It installs nothing and changes no Windows settings.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

function Say($text, $color = 'White') { Write-Host $text -ForegroundColor $color }

function Get-BootFile($url, $outFile, $required) {
    for ($try = 1; $try -le 3; $try++) {
        try {
            Invoke-WebRequest -Uri $url -OutFile $outFile -UseBasicParsing
            if ((Get-Item $outFile).Length -gt 100KB) { return $true }
            Remove-Item $outFile -Force -ErrorAction SilentlyContinue
        } catch {
            Start-Sleep -Seconds 2
        }
    }
    if ($required) { throw "Could not download $url" }
    return $false
}

Say ''
Say '=== PXE Boot Kit setup ===' 'Cyan'
Say ''

try {
    $desktop = [Environment]::GetFolderPath('Desktop')
    $dir = Join-Path $desktop 'PXE'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Say "[1/4] Folder ready: $dir" 'Green'

    Say '[2/4] Downloading the netboot.xyz UEFI boot file (about 1 MB)...'
    Get-BootFile 'https://boot.netboot.xyz/ipxe/netboot.xyz.efi' (Join-Path $dir 'netboot.xyz.efi') $true | Out-Null
    Say '      Done: netboot.xyz.efi' 'Green'

    Say '      Trying the optional Secure Boot version...'
    $ok = Get-BootFile 'https://boot.netboot.xyz/ipxe/netboot.xyz-metal.efi' (Join-Path $dir 'netboot.xyz-metal.efi') $false
    if ($ok) { Say '      Done: netboot.xyz-metal.efi' 'Green' }
    else     { Say '      Skipped (not needed unless Secure Boot causes trouble).' 'Yellow' }

    Say '[3/4] Looking up this computer''s IP address...'
    $ips = Get-NetIPAddress -AddressFamily IPv4 |
        Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } |
        ForEach-Object { '{0,-32} {1}' -f $_.InterfaceAlias, $_.IPAddress }
    $ipText = "Your computer's IP address(es). Use the one for your Wi-Fi adapter`r`nin Tiny PXE Server (the 'Option 54' / server IP box):`r`n`r`n" + ($ips -join "`r`n")
    Set-Content -Path (Join-Path $dir 'MY_IP_ADDRESS.txt') -Value $ipText
    Say ''
    $ips | ForEach-Object { Say "      $_" 'Yellow' }
    Say ''
    Say '      (Also saved to MY_IP_ADDRESS.txt in the PXE folder.)'

    Say '[4/4] Opening the Tiny PXE Server download page and your PXE folder...'
    Start-Process 'https://erwan.labalec.fr/tinypxeserver/'
    Start-Process $dir

    Say ''
    Say 'ALL DONE. Now go back to 1_START_HERE.txt and continue at STEP 2.' 'Cyan'
}
catch {
    Say ''
    Say 'Something went wrong:' 'Red'
    Say ('  ' + $_.Exception.Message) 'Red'
    Say ''
    Say 'Most common causes: no internet connection, or a work/school network' 'Yellow'
    Say 'that blocks downloads. Check your internet and run this file again.' 'Yellow'
}
