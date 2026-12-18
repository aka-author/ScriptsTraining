. "$PSScriptRoot\common.ps1"

Write-Host 'Convert PlantUML diagrams to SVG'
New-Item -ItemType Directory -Force -Path $Img | Out-Null

& java -XX:-UsePerfData -jar $PlantUml -charset UTF-8 -tsvg -o $Img (Join-Path $Processes '*.wsd')
