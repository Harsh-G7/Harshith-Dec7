$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $projectRoot

New-Item -ItemType Directory -Path ".\evidence" -Force | Out-Null
Start-Transcript -Path ".\evidence\deployment.txt" -Force

try {
    Write-Host "`n=== Environment checks ===" -ForegroundColor Cyan
    terraform version
    if ($LASTEXITCODE -ne 0) { throw "terraform version failed" }

    docker version
    if ($LASTEXITCODE -ne 0) { throw "docker version failed" }

    docker ps
    if ($LASTEXITCODE -ne 0) { throw "docker ps failed" }

    Write-Host "`n=== Terraform initialization and validation ===" -ForegroundColor Cyan
    terraform init
    if ($LASTEXITCODE -ne 0) { throw "terraform init failed" }

    terraform fmt -recursive
    if ($LASTEXITCODE -ne 0) { throw "terraform fmt failed" }

    terraform validate
    if ($LASTEXITCODE -ne 0) { throw "terraform validate failed" }

    Write-Host "`n=== Terraform plan and apply ===" -ForegroundColor Cyan
    terraform plan -out=".\evidence\deployment.tfplan"
    if ($LASTEXITCODE -ne 0) { throw "terraform plan failed" }

    terraform apply -auto-approve ".\evidence\deployment.tfplan"
    if ($LASTEXITCODE -ne 0) { throw "terraform apply failed" }

    Write-Host "`n=== Docker and application verification ===" -ForegroundColor Cyan
    docker ps
    if ($LASTEXITCODE -ne 0) { throw "docker ps failed after deployment" }

    docker network inspect harshith-dec7-network
    if ($LASTEXITCODE -ne 0) { throw "docker network inspect failed" }

    & ".\scripts\verify.ps1"

    Write-Host "`n=== Idempotency check ===" -ForegroundColor Cyan
    terraform plan -detailed-exitcode
    $planExitCode = $LASTEXITCODE
    if ($planExitCode -eq 2) { throw "The second Terraform plan reported changes" }
    if ($planExitCode -ne 0) { throw "The second Terraform plan failed" }

    Write-Host "`nDEPLOYMENT AND VERIFICATION COMPLETED SUCCESSFULLY" -ForegroundColor Green
    Write-Host "Capture the terminal evidence before running destroy.ps1."
}
finally {
    Stop-Transcript
}
