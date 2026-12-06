$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $projectRoot

New-Item -ItemType Directory -Path ".\evidence" -Force | Out-Null
Start-Transcript -Path ".\evidence\destroy.txt" -Force

try {
    terraform destroy -auto-approve
    if ($LASTEXITCODE -ne 0) { throw "terraform destroy failed" }

    Write-Host "`n=== Remaining Docker containers ===" -ForegroundColor Cyan
    docker ps

    Write-Host "`nDESTROY COMPLETED SUCCESSFULLY" -ForegroundColor Green
}
finally {
    Stop-Transcript
}
