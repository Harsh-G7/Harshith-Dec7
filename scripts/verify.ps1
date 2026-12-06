$ErrorActionPreference = "Stop"

$baseUrl = "http://127.0.0.1:8080"

Write-Host "Checking that exactly the assignment containers are running..."
$runningContainers = @(docker ps --filter "name=^/app$" --filter "name=^/web$" --format "{{.Names}}")
if ($LASTEXITCODE -ne 0) {
    throw "docker ps failed. Confirm Docker Desktop is running."
}
if ($runningContainers.Count -ne 2 -or "app" -notin $runningContainers -or "web" -notin $runningContainers) {
    throw "Expected the app and web containers. Found: $($runningContainers -join ', ')"
}
Write-Host "PASS: Both Terraform-managed containers are running."

Write-Host "Checking that Flask has no host-published port..."
$appPorts = docker port app
if ($LASTEXITCODE -ne 0) {
    throw "Unable to inspect the app container ports."
}
if ($appPorts) {
    throw "Flask must remain private, but Docker reports: $appPorts"
}
Write-Host "PASS: Flask port 5000 is private."

Write-Host "Checking Flask health endpoint through Nginx..."
$health = $null
$maximumAttempts = 30

for ($attempt = 1; $attempt -le $maximumAttempts; $attempt++) {
    try {
        $health = Invoke-RestMethod -Uri "$baseUrl/health"
        break
    }
    catch {
        if ($attempt -eq $maximumAttempts) {
            throw "Flask did not become ready after $maximumAttempts attempts. Last error: $($_.Exception.Message)"
        }

        Write-Host "Flask is still starting ($attempt/$maximumAttempts). Retrying in 2 seconds..."
        Start-Sleep -Seconds 2
    }
}

if ($health.status -ne "healthy" -or $health.service -ne "flask-app") {
    throw "Unexpected health response: $($health | ConvertTo-Json -Compress)"
}
Write-Host "PASS: Nginx reached Flask and returned a healthy response."

Write-Host "Checking Nginx security headers..."
$response = Invoke-WebRequest -UseBasicParsing -Uri "$baseUrl/health"
$requiredHeaders = @(
    "Content-Security-Policy",
    "Referrer-Policy",
    "X-Content-Type-Options",
    "X-Frame-Options"
)

foreach ($header in $requiredHeaders) {
    if (-not $response.Headers[$header]) {
        throw "Required security header is missing: $header"
    }
    Write-Host "PASS: $header = $($response.Headers[$header])"
}

Write-Host "All automated verification checks passed."

