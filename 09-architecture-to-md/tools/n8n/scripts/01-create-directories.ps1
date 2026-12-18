. "$PSScriptRoot\common.ps1"

Write-Host 'Create required directories'
New-Item -ItemType Directory -Force -Path $Tmp, $Out, $Img | Out-Null
