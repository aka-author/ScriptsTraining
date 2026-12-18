$ErrorActionPreference = 'Stop'

$N8nDir = Split-Path -Parent $PSScriptRoot
$Tools = Split-Path -Parent $N8nDir
$Root = Split-Path -Parent $Tools

$Src = Join-Path $Root 'src'
$Processes = Join-Path $Src 'processes'
$Tmp = Join-Path $Root 'tmp'
$Img = Join-Path $Tmp 'img'
$Out = Join-Path $Root 'out'

$PlantUml = 'C:\PlantUML\bin\plantuml.jar'
$Saxon = 'C:\Saxon\saxon9.jar'
$Xsl = Join-Path $Tools 'xsl\am-to-md.xsl'
$Pandoc = 'C:\Program Files\Pandoc\pandoc.exe'
$Template = Join-Path $Tools 'tex\pdf-template.tex'

$Arch = Join-Path $Src 'arch\EasyKYC.archimate'
$Md = Join-Path $Tmp 'archdesc.md'
$Pdf = Join-Path $Out 'archdesc.pdf'
$Tex = Join-Path $Tmp 'input.tex'
