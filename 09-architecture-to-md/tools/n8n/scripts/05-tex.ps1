. "$PSScriptRoot\common.ps1"

Write-Host 'Convert Markdown to LaTeX'
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null

$env:PATH = "C:\rsvg\bin;C:\tex\MiKTeX\miktex\bin\x64;$env:PATH"

& $Pandoc $Md `
  "--resource-path=$Img" `
  "--template=$Template" `
  '--toc' `
  '--number-sections' `
  '--shift-heading-level-by=-1' `
  '-V' 'lang=ru-RU' `
  '-V' 'mainfont=Times New Roman' `
  '-t' 'latex' `
  '-o' $Tex
