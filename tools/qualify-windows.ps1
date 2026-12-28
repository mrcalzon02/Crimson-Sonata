# Invoke in a signed-in desktop session with the Godot console binary.
param([Parameter(Mandatory=$true)][string]$Godot)
$ErrorActionPreference = "Stop"
$engine = (Get-Command $Godot -CommandType Application).Source
$version = & $engine --version
if ($LASTEXITCODE -ne 0 -or "$version" -notlike "4.8.*") { throw "Expected Godot 4.8 console executable" }
$shots = Join-Path ([IO.Path]::GetTempPath()) ("Sonata-" + [guid]::NewGuid())
$project = (Resolve-Path (Join-Path $PSScriptRoot "../prototype")).Path
Write-Output "Godot $version | screenshots in $shots"
& $engine --path $project --windowed --resolution 1280x720 --fixed-fps 60 --script visual_check.gd -- "--shots=$shots"
if ($LASTEXITCODE -ne 0) { throw "Godot capture failed" }
foreach ($name in "01-ward","02-arch","03-medical-tram","04-tollkeeper","05-title","06-hud","07-expedition","08-logs","09-equipment","10-controls") {
    $file = Get-Item (Join-Path $shots "$name.png")
    if ($file.Length -eq 0) { throw "Empty capture $name" }
    Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256
}
