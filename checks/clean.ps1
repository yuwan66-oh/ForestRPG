param(
    [string]$Name=('clean'+(Get-Date -Format 'yyyyMMddHHmmss')),
    [switch]$Package
)
$ErrorActionPreference='Stop'
if ($Name -notmatch '^[A-Za-z0-9]+$') { throw 'Use a new alphanumeric name' }
$project=(Get-Item -LiteralPath $PSScriptRoot).Parent.FullName
$qa=Join-Path $PSScriptRoot 'journey'
$stage=Join-Path $qa "$Name\ForestRPG"
$engine='D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
$tool=Join-Path $PSScriptRoot 'portable.py'
$importLog=Join-Path $qa ($Name+'_import.log')
$playLog=Join-Path $qa ($Name+'_play.log')
$failure='ERROR:|WARNING:|SCRIPT ERROR|FAILED|leaked at exit'
if (Test-Path -LiteralPath (Join-Path $qa $Name)) { throw 'Fresh folder required' }
python -X utf8 -B $tool --stage --name $Name
if ($LASTEXITCODE -ne 0) { throw 'Staging failed' }
foreach ($path in @('assets\raw','.godot')) {
    if (Test-Path -LiteralPath (Join-Path $stage $path)) { throw "Unexpected $path" }
}
& (Join-Path $stage 'Play.cmd') --prepare 2>&1 | Out-File -FilePath $importLog -Encoding utf8
if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $importLog -Pattern $failure)) {
    throw "Check $importLog"
}
if (!(Test-Path -LiteralPath (Join-Path $stage '.godot\uid_cache.bin'))) { throw 'No imported cache' }
$scenarios=@('matte','warm','journey','reunion','pack','through','routes','roundtrip','items','dawn','stag','title')
foreach ($id in $scenarios) {
    $result=& $engine --path $stage --headless --fixed-fps 60 --script "res://checks/$id.gd" 2>&1
    $code=$LASTEXITCODE
    $result | Out-File -LiteralPath $playLog -Encoding utf8 -Append
    $result | Select-Object -Last 1 | Write-Output
    if ($code -ne 0 -or ($result | Select-String -Pattern $failure) -or !($result | Select-String 'PASS')) {
        throw "Clean replay failed on $id, check $playLog"
    }
}
'FRESH CACHE PASS' | Tee-Object -FilePath $playLog -Append
if ($Package) {
    python -X utf8 -B $tool --zip --name $Name
    if ($LASTEXITCODE -ne 0) { throw 'Package validation failed' }
}
