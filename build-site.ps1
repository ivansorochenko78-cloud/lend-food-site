# Build LEND_FOOD site with inlined availability statuses
# Reads availability.json -> injects JSON into <script> -> bundles
$ErrorActionPreference = 'Stop'
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $dir

$html = 'lend_food_brand.html'
$site = 'lend_food_brand_site.html'
$avail = 'availability.json'
$tmp = '_build_src.html'

$rawJson = [System.IO.File]::ReadAllText((Join-Path $dir $avail), [System.Text.Encoding]::UTF8)

$src = [System.IO.File]::ReadAllText((Join-Path $dir $html), [System.Text.Encoding]::UTF8)
$inject = "<script>window.__AVAIL__ = $rawJson;</script>"
$src = $src -replace [regex]::Escape('window.__AVAIL__ = window.__AVAIL__ || null;'), '/* __AVAIL_INJECTED__ */'
$src = $src -replace '(?s)<head>', ('<head>' + $inject)
[System.IO.File]::WriteAllText((Join-Path $dir $tmp), $src, (New-Object System.Text.UTF8Encoding($false)))

multitool-node --skill websites site.cjs bundle $tmp $site 2>&1 | Out-Null
Remove-Item -LiteralPath (Join-Path $dir $tmp) -Force

$jp = $rawJson | ConvertFrom-Json
$off = ($jp.items.PSObject.Properties | Where-Object { $_.Value -eq $false }).Count
Write-Output ("DONE. Off items: {0}. Bundle: {1}" -f $off, $site)