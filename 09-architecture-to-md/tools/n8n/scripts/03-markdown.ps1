. "$PSScriptRoot\common.ps1"

Write-Host 'Convert ArchiMate architecture to Markdown'
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null

& java -XX:-UsePerfData -jar $Saxon "-s:$Arch" "-xsl:$Xsl" "-o:$Md"
