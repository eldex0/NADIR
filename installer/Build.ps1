param([string]$Bin = "$PSScriptRoot\..\dist",[string]$Compiler = 'makensis.exe',[switch]$Preview)
$ErrorActionPreference='Stop'
Push-Location $PSScriptRoot
try {
 $csc="$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
 & $csc /nologo /target:winexe /optimize+ /win32icon:mark.ico /out:Wizard.exe /resource:scene.jpg,scene /resource:../game/locales.txt,locales /resource:../game/fonts/tomorrow_Tomorrow-BlackItalic.ttf,title Wizard.cs
 if ($LASTEXITCODE) {throw 'Wizard compilation failed'}
 if($Preview) {
   foreach ($lang in @('fr','ja','de')) {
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
 $path=(Resolve-Path $Bin).Path
 & $Compiler /V3 "/DBIN=$path" Nadir.nsi
 if($LASTEXITCODE){throw 'Installer compilation failed'}
} finally {Pop-Location}
