# Run from a fresh checkout with PowerShell 7. No captured QA data is required.
param([string]$Engine = $env:GODOT_CONSOLE)
$ErrorActionPreference = 'Stop'
$project = (Get-Item -LiteralPath $PSScriptRoot).Parent.FullName
if (-not $Engine) {
    $Engine = (Get-Command godot -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
}
if (-not $Engine) { throw 'Set GODOT_CONSOLE to the Godot 4.7.2 console executable.' }
$version = & $Engine --version
if ($LASTEXITCODE -ne 0 -or $version -notmatch '^4\.7\.2(\.|$)') { throw "Expected Godot 4.7.2, got $version" }

function Invoke-LanternTest([string]$Case, [string[]]$Options, [string]$Pass) {
    $output = & $Engine --headless --path $project @Options 2>&1
    $status = $LASTEXITCODE
    if ($status -ne 0 -or ($output -match 'ERROR:|WARNING:|SCRIPT ERROR|FAILED|leaked at exit') -or
        ($Pass -and -not ($output -match $Pass))) {
        $output | Write-Output
        throw "Godot check failed ($Case, exit $status)"
    }
    if ($Pass) { $output | Select-Object -Last 1 }
    else { Write-Output "Godot $version import OK" }
}

# The editor ignores the test tree. Create fresh report directories on a clean checkout.
foreach ($folder in 'journey','arena','stag','seven','eight','nine','ten') {
    $reports = Join-Path $PSScriptRoot $folder
    if (-not (Test-Path -LiteralPath $reports -PathType Container)) {
        $null = New-Item -ItemType Directory -Path $reports
    }
}
Invoke-LanternTest 'import' @('--import') ''
foreach ($case in 'title','frontier','routes','through','battle_rules','advanced_rules','matte','seven_maps','seven_pulse','seven_build','seven_owl',
                  'eight_growth','eight_tree','eight_skills','eight_forge','eight_hunts','eight_balance','eight_tower','eight_guides','eight_bank','eight_arrivals','eight_pace','eight_receipts',
                  'nine_rig','nine_landings','nine_paths','nine_walk','nine_sights','nine_atlas','nine_saves',
                  'ten_route','ten_steps','ten_chambers','ten_collect','ten_lamps','ten_rules','ten_ray','ten_archive','ten_ensemble') {
    # Passing res://checks/ makes the game's test mode bypass player saves.
    $pass = if ($case -in 'battle_rules','advanced_rules') { 'tests=[1-9]\d* failures=0\b' } else { ' PASS$' }
    Invoke-LanternTest $case @('--fixed-fps','60','--script',"res://checks/$case.gd") $pass
}
Write-Output 'ForestRPG smoke PASS'
