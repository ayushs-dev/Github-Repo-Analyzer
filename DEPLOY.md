# Deploying to Oracle Cloud (Always Free)

Terraform creates one small ARM server. GitHub Actions builds and tests every pull request, and deploys `main` to the server.

The development setup (`docker-compose.yml`) is unchanged.

## 1. Accounts and tools (once)

- Create an Oracle Cloud account. Note your **home region**; free resources exist only there.
- Install Terraform and the OCI CLI, then run `oci setup config` and upload the public API key it prints.
- Make an SSH key for deploys: `ssh-keygen -t ed25519 -f ~/.ssh/repo-analyzer`

## 2. Create the server

```bash
cd infra
cp terraform.tfvars.example terraform.tfvars   # fill in your values
terraform init
terraform plan                                 # read this before applying
terraform apply
```

Keep `terraform.tfstate` safe and out of Git. "Out of host capacity" means Oracle has no free ARM servers in your region at that moment; try again later.

Stay within the Always Free limits shown in your console. The default here is 1 OCPU and 6 GB.

## 3. Point the domain at it

In Cloudflare DNS, add an `A` record `analyzer` with the server's IP. Set it to **DNS only** so Caddy can get its own certificate.

## 4. Add the app's secrets on the server

```bash
ssh -i ~/.ssh/repo-analyzer ubuntu@SERVER_IP
cloud-init status --wait
cd /opt/repo-analyzer
cp deploy/env.example deploy/.env && chmod 600 deploy/.env
nano deploy/.env                               # token and database password
```

Then start it the first time, after this setup has been merged to `main`:

```bash
git pull
docker compose -f deploy/docker-compose.prod.yml up -d --build --wait
```

## 5. Turn on automated deploys

In the GitHub repository, under Settings → Secrets and variables → Actions:

| Kind | Name | Value |
|---|---|---|
| Secret | `DEPLOY_HOST` | the server's IP |
| Secret | `DEPLOY_SSH_KEY` | contents of `~/.ssh/repo-analyzer` |
| Secret | `DEPLOY_KNOWN_HOSTS` | output of `ssh-keyscan SERVER_IP`, checked against the server's fingerprint |
| Variable | `DEPLOY_ENABLED` | `true` |

## 6. Public uptime page

Use a monitor that runs somewhere other than this server, so it still works when the server is down. For example, create a free UptimeRobot monitor for `https://analyzer.ayushbuilds.dev/api/health` and publish its status page.
