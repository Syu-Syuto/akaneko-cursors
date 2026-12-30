param([ValidateSet("Animated","Static","Restore")][string]$Mode)
$ErrorActionPreference="Stop"
$names="Arrow Help AppStarting Wait Cross IBeam NWPen No SizeNS SizeWE SizeNWSE SizeNESW SizeAll UpArrow Hand Pin Person".Split(" ")
$dir=Join-Path $env:LOCALAPPDATA "AkanekoCursor17"
$save=Join-Path $dir "previous.xml"
$key=[Microsoft.Win32.Registry]::CurrentUser.OpenSubKey("Control Panel\Cursors",$true)
function Read-CursorSettings {
 foreach($n in $names){
  $has=$key.GetValueNames() -contains $n
  $kind=if($has){$key.GetValueKind($n).ToString()}else{"None"}
  [pscustomobject]@{Name=$n;Kind=$kind;Value=$key.GetValue($n,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)}
 }
}
function Write-CursorSettings($items){
 foreach($item in $items){
  if($item.Kind -eq "None"){$key.DeleteValue($item.Name,$false)}
  else{$key.SetValue($item.Name,$item.Value,[Microsoft.Win32.RegistryValueKind]$item.Kind)}
 }
 $key.Flush()
 if(![AkanekoNative]::SystemParametersInfo(87,0,[IntPtr]::Zero,2)){throw "Could not reload cursors."}
}
Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class AkanekoNative { [DllImport("user32.dll",EntryPoint="SystemParametersInfoW")] public static extern bool SystemParametersInfo(uint action,uint param,IntPtr data,uint flags); }'
$before=@(Read-CursorSettings)
if($Mode -eq "Restore"){
 $target=Import-Clixml -LiteralPath $save
 if(($target.Name -join ",") -ne ($names -join ",")){throw "Invalid backup."}
}else{
 $ext=if($Mode -eq "Animated"){".ani"}else{".cur"}
 $dest=Join-Path $dir $Mode
 New-Item -ItemType Directory -Force -Path $dest | Out-Null
 $target=foreach($n in $names){
  $path=Join-Path $dest ($n+$ext)
  Copy-Item -LiteralPath (Join-Path $PSScriptRoot "$Mode\$n$ext") -Destination $path -Force
  [pscustomobject]@{Name=$n;Kind="String";Value=$path}
 }
 if(!(Test-Path -LiteralPath $save)){Export-Clixml -InputObject $before -LiteralPath $save -NoClobber}
}
try{Write-CursorSettings $target}
catch{Write-CursorSettings $before;throw}
$key.Close()
if($Mode -eq "Restore"){Move-Item -LiteralPath $save -Destination ($save+"."+[guid]::NewGuid())}
Write-Host "Akaneko - $Mode OK"
