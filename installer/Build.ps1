param(
  [string]$Bin = "$PSScriptRoot\..\dist",
  [string]$Compiler = 'makensis.exe',
  [string]$Version = '1.5.0',
  [switch]$Preview
)
$ErrorActionPreference='Stop'
Push-Location $PSScriptRoot
try {
 if(!(Test-Path $Bin)){New-Item -ItemType Directory -Force $Bin | Out-Null}
 $Bin=(Resolve-Path $Bin).Path
 foreach($doc in @('Lisez-moi.txt','Licences.txt')){
   $target=Join-Path $Bin $doc
   $source=(Resolve-Path (Join-Path $PSScriptRoot "..\$doc")).Path
   if($source -ne $target){Copy-Item -LiteralPath $source -Destination $target -Force}
 }
 if(!$Preview){
   $exe=Join-Path $Bin 'NADIR.exe'
   if(!(Test-Path $exe)){throw "Missing $exe. Export the game to $Bin first."}
 }
 $csc="$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
 & $csc /nologo /target:winexe /optimize+ /win32icon:mark.ico /out:Wizard.exe /resource:scene.jpg,scene /resource:../game/locales.txt,locales /resource:../game/fonts/tomorrow_Tomorrow-BlackItalic.ttf,title Wizard.cs
 if ($LASTEXITCODE) {throw 'Wizard compilation failed'}
 if($Preview) {
   foreach ($lang in @('fr','ja','de','en')) {
    $app=Start-Process -FilePath '.\Wizard.exe' -ArgumentList "install $lang preview" -WindowStyle Hidden -PassThru -Wait
    if($app.ExitCode){throw 'Render failed'}
   }
   return
 }
 $lines=Get-Content -Encoding UTF8 ../game/locales.txt | Select-Object -Skip 1
 $i=0
 $map=foreach ($line in $lines) {
   if(!$line){continue}
   $locale=$line.Split('|')[0]
   if($locale -notmatch '^[a-z]{2}$'){throw "Invalid language"}
   '${If} $0 = '+$i
   ' StrCpy $LangCode "'+$locale+'"'
   '${EndIf}'
   $i++
 }
 $map | Set-Content -Encoding ASCII Languages.nsh
 & $Compiler /V3 "/DBIN=$Bin" "/DVERSION=$Version" Nadir.nsi
 if($LASTEXITCODE){throw 'Installer compilation failed'}
 $setup=Join-Path $Bin "NADIR-Setup-$Version.exe"
 if(!(Test-Path $setup)){throw "Missing $setup"}
 $size=[math]::Round((Get-Item $setup).Length/1MB,1)
 Write-Host "Built $setup ($size MB)"
} finally {Pop-Location}
