param(
    [string]$Label='current',
    [string[]]$Visual=@(),
    [switch]$Complete,
    [switch]$Extended,
    [switch]$Full
)
$ErrorActionPreference='Stop'
if ($Complete) {
    $Visual=@('audio','weather','title','cast','inn','interactions','pack','warm','items','dawn','stag','reunion','roundtrip','matte','journey')
}
$game=(Get-Item -LiteralPath $PSScriptRoot).Parent.FullName
$godot='D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
$journey=Join-Path $PSScriptRoot 'journey'
$log=Join-Path $journey "$Label.log"
$start=[DateTime]::Now
Set-Content -LiteralPath $log -Value "Godot suite $Label $start" -Encoding utf8
function Invoke-ForestCheck([string]$ScriptName,[bool]$Graphics,[string[]]$Extra=@()) {
    $options=@('--path',$game,'--fixed-fps','60','--script',"res://checks/$ScriptName.gd")
    if (!$Graphics) { $options+='--headless' }
    if ($Extra.Count -gt 0) { $options+='--';$options+=$Extra }
    ">>> $ScriptName $Extra" | Tee-Object -FilePath $log -Append
    $result=& $godot @options 2>&1
    $code=$LASTEXITCODE
    $result | Out-File $log -Append -Encoding utf8
    $result | Select-Object -Last 2 | Write-Output
    $errors=$result | Select-String -Pattern 'ERROR:|WARNING:|SCRIPT ERROR|FAILED|leaked at exit'
    $passed=$result | Select-String -Pattern 'PASS|tests=\d+ failures=0'
    if ($code -ne 0 -or $errors -or -not $passed) {
        $result | Select-Object -Last 30 | Write-Output
        throw "Check $ScriptName exit $code, see $log"
    }
}
function Test-ForestSources {
    $before=Get-Content -LiteralPath (Join-Path $journey 'protected.json') -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
    foreach ($key in $before.Keys) {
        if ((Get-FileHash -LiteralPath (Join-Path $game $key)).Hash -ne $before[$key]) {throw "Protected source mismatch $key"}
    }
    $textures=Get-ChildItem -LiteralPath (Join-Path $game 'assets') -File -Recurse -Filter '*.png.import'
    foreach ($f in $textures) {
        $config=[IO.File]::ReadAllText($f.FullName)
        if (!$config.Contains('compress/mode=0') -or !$config.Contains('mipmaps/generate=false')) {throw "Texture flags: $($f.FullName)"}
    }
    "PASS protected $($before.Count), lossless and no mipmaps $($textures.Count)" | Tee-Object -FilePath $log -Append
}
Test-ForestSources
if ($Complete -or $Visual -contains 'stag') {
    python -B -X utf8 (Join-Path $game 'tools\build_stag_actions.py') --check | Tee-Object -FilePath $log -Append
    if ($LASTEXITCODE -ne 0) {throw 'Stag matte or anchor mismatch'}
}
foreach ($name in $Visual) {
    Invoke-ForestCheck $name $true
    if ($name -eq 'stag') {
        python -B -X utf8 (Join-Path $game 'checks\stag_pixels.py') | Tee-Object -FilePath $log -Append
        if ($LASTEXITCODE -ne 0) {throw 'Rendered stag motion mismatch'}
    }
}
Invoke-ForestCheck 'verify' $true
Invoke-ForestCheck 'town' $true
Invoke-ForestCheck 'routes' $false
Invoke-ForestCheck 'trail' $true
Invoke-ForestCheck 'through' $false
Invoke-ForestCheck 'battle_rules' $false
Invoke-ForestCheck 'advanced_rules' $false
Invoke-ForestCheck 'battle' ($Full.IsPresent -or $Complete.IsPresent) @('--full')
if ($Extended -or $Complete) {Invoke-ForestCheck 'battle' $false @('--full','--alternate')}
Test-ForestSources
"SUITE PASS $Label -- $([Math]::Round(([DateTime]::Now-$start).TotalSeconds,2))s" | Tee-Object -FilePath $log -Append
