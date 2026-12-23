param([Parameter(Mandatory=$true)][string]$Name)
$ErrorActionPreference='Stop'
if ($Name -notmatch '^[A-Za-z0-9]+$') {throw 'Use an imported test copy'}
$qa=Join-Path $PSScriptRoot 'journey'
$stage=Join-Path $qa "$Name\ForestRPG"
$engine='D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
$probe=Join-Path $stage 'profile_probe.gd'
$config=Join-Path $stage 'override.cfg'
$log=Join-Path $qa 'restart.log'
$token='ForestRPG_Probe_'+[Guid]::NewGuid().ToString('N')
$profiles=[IO.Path]::GetFullPath((Join-Path $env:APPDATA 'Godot\app_userdata'))
$user=Join-Path $profiles $token
foreach($file in @($config,$probe,$user)){
    if(Test-Path -LiteralPath $file){throw "Expected an unused test location $file"}
}
if (!(Test-Path -LiteralPath (Join-Path $stage '.godot\uid_cache.bin'))) {throw 'Run clean.ps1 first'}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'restart.gd') -Destination $probe
Set-Content -LiteralPath $config -Value @('[application]',('config/name="'+$token+'"')) -Encoding ascii
Set-Content -LiteralPath $log -Value 'Isolated profile. Separate engine processes.' -Encoding utf8
try {
    foreach($phase in @('write','resume','recover','resume')){
        if($phase -eq 'recover'){
            # Only this unique temporary profile can be used for failure injection.
            $trip=Join-Path $user 'lantern_trip_v1.cfg'
            if (!(Test-Path -LiteralPath ($trip+'.bak')) -or !(Test-Path -LiteralPath $trip)){throw 'Missing test save'}
            Set-Content -LiteralPath $trip -Value @('[adventure]','version=0') -Encoding ascii
        }
        $result=& $engine --headless --path $stage --fixed-fps 60 --script res://profile_probe.gd -- $phase $user 2>&1
        $code=$LASTEXITCODE
        $result | Tee-Object -FilePath $log -Append
        if ($code -ne 0 -or ($result | Select-String -Pattern 'ERROR:|WARNING:|FAILED|leaked at exit') -or !($result | Select-String 'PROFILE PASS')){
            throw "See $log"
        }
    }
    'RESTART PASS' | Tee-Object -FilePath $log -Append
} finally {
    Remove-Item -LiteralPath $probe,$config -Force
    if(Test-Path -LiteralPath $user){
        $item=Get-Item -LiteralPath $user -Force
        if($item.FullName -cne $user -or $item.Parent.FullName -ine $profiles -or $item.Name -cne $token -or $item.Name -notmatch '^ForestRPG_Probe_[0-9a-f]{32}$' -or $item.Attributes.HasFlag([IO.FileAttributes]::ReparsePoint) -or (Get-ChildItem -LiteralPath $user -Recurse -Attributes ReparsePoint -Force)){
            throw 'Unexpected test profile path'
        }
        Remove-Item -LiteralPath $item.FullName -Recurse -Force
    }
}
