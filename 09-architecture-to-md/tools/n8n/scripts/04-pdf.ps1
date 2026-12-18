. "$PSScriptRoot\common.ps1"

Write-Host 'Convert Markdown to PDF'
New-Item -ItemType Directory -Force -Path $Out, $Tmp | Out-Null

$env:PATH = "C:\rsvg\bin;C:\tex\MiKTeX\miktex\bin\x64;$env:PATH"

& $Pandoc $Md `
  "--resource-path=$Img" `
  "--template=$Template" `
  '--toc' `
  '--number-sections' `
  '--shift-heading-level-by=-1' `
  '-V' 'lang=ru-RU' `
  '-V' 'mainfont=Times New Roman' `
  '--pdf-engine=xelatex' `
  "--template=$Template" `
  '--pdf-engine-opt=-interaction=nonstopmode' `
  '--pdf-engine-opt=-quiet' `
  "--pdf-engine-opt=-output-directory=$Tmp" `
  '-o' $Pdf
