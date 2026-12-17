<#
.SYNOPSIS
    Download and apply today's 4K Microsoft Bing wallpaper from bingwalls.com.
.DESCRIPTION
    Fetches today's wallpaper metadata from the public BingWalls JSON feed
    (https://bingwalls.com/developers), downloads the 4K image, and sets it
    as your Windows desktop wallpaper.
.EXAMPLE
    .\bingwalls-windows.ps1 -Region en-US -Size 4k
#>
param(
    [string]$Region = "en-US",
    [ValidateSet("4k", "1920")]
    [string]$Size = "4k",
    [string]$SaveDir = (Join-Path $env:USERPROFILE "Pictures\BingWalls"),
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$ApiUrl = "https://bingwalls.com/feed/today.json?region=$Region"

$Response = Invoke-RestMethod -Uri $ApiUrl -Method Get -TimeoutSec 20
$Wallpaper = $Response.wallpaper

if (-not $Wallpaper) {
    throw "No wallpaper returned from $ApiUrl"
}

$ImageUrl = if ($Size -eq "1920") { $Wallpaper.imageUrl } else { $Wallpaper.download4kUrl }
$OutFile = Join-Path $SaveDir ("bing-{0}-{1}-{2}.jpg" -f $Wallpaper.date, $Response.region, $Size)

if ($DryRun) {
    Write-Host "[dry-run] Region : $($Response.region)"
    Write-Host "[dry-run] Date   : $($Wallpaper.dateFormatted)"
    Write-Host "[dry-run] Title  : $($Wallpaper.title)"
    Write-Host "[dry-run] Credit : $($Wallpaper.credit)"
    Write-Host "[dry-run] Image  : $ImageUrl"
    Write-Host "[dry-run] Page   : $($Wallpaper.pageUrl)"
    Write-Host "[dry-run] Target : $OutFile"
    return
}

if (-not (Test-Path -Path $SaveDir)) {
    New-Item -ItemType Directory -Path $SaveDir -Force | Out-Null
}

Invoke-WebRequest -Uri $ImageUrl -OutFile $OutFile -TimeoutSec 60

Add-Type @"
using System.Runtime.InteropServices;
public class BingWallsNative {
    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@

$SPI_SETDESKWALLPAPER = 0x0014
$SPIF_UPDATEINIFILE = 0x01
$SPIF_SENDCHANGE = 0x02

[BingWallsNative]::SystemParametersInfo($SPI_SETDESKWALLPAPER, 0, $OutFile, $SPIF_UPDATEINIFILE -bor $SPIF_SENDCHANGE) | Out-Null

Write-Host "Updated Windows wallpaper: $($Wallpaper.title) ($OutFile)"
Write-Host "More info: $($Wallpaper.pageUrl)"
