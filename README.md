# Harshith@Dec7 - Secure Web Application

For this assignment I chose **Option 1: Secure Web Application**. The project uses Terraform to create two containers: an Nginx reverse proxy and a private Flask application. Both containers share one custom Docker network.

## Industry application

This setup is similar to how a web application can be placed behind a reverse proxy in a real environment. Nginx is the only service exposed to the host, on `127.0.0.1:8080`. It sends requests to Flask using the container name `app`, so the Flask port is not directly exposed. The mounted Nginx configuration adds a few common security headers, and Flask runs with Gunicorn instead of its development server.

## Architecture

```text
Host (127.0.0.1:8080) -> Nginx container (web) -> Flask container (app:5000)
                                      shared network: harshith-dec7-network
```

## Prerequisites

- Docker Desktop with the Linux container engine running
- Terraform 1.5 or newer
- Git

## Deploy

Run these commands from the repository root:

```powershell
terraform version
docker version
docker ps
terraform init
terraform fmt
terraform validate
terraform plan -out=deployment.tfplan
terraform apply deployment.tfplan
```

On Windows, the same deployment and verification steps can be run together with:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\deploy-and-verify.ps1
```

The script saves a copy of its terminal output in `evidence/deployment.txt` for the Canvas evidence.

## Verify

```powershell
docker ps
docker network inspect harshith-dec7-network
curl.exe http://127.0.0.1:8080/
curl.exe http://127.0.0.1:8080/health
curl.exe -I http://127.0.0.1:8080/health
powershell -ExecutionPolicy Bypass -File .\scripts\verify.ps1
terraform plan
```

The health request should return:

```json
{"service":"flask-app","status":"healthy"}
```

The final `terraform plan` must report **No changes**. `docker ps` must show exactly the assignment containers `web` and `app`; only `web` publishes a host port.

## Destroy

Collect screenshots or terminal output before destroying the infrastructure, then run:

```powershell
terraform destroy
```

Confirm the prompt with `yes`. The expected result is `Destroy complete`.

The included Windows helper performs the same cleanup and saves the output:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\destroy.ps1
```

## Evidence checklist

1. `docker ps` showing `web` and `app`.
2. Network inspection showing both containers on `harshith-dec7-network`.
3. Successful `/health` response and automated security-header checks.
4. Second `terraform plan` reporting no changes.
5. `terraform destroy` reporting successful completion.
