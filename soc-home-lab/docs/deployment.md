# Deploy the Wazuh central components

This guide deploys the official Wazuh single-node Docker stack. It deliberately uses the upstream Compose files rather than maintaining a fork of Wazuh's deployment manifests in this repository.

## 1. Host prerequisites

Use a dedicated Linux VM or physical host on your private lab network. The current Wazuh Docker documentation lists these single-node minimums:

- 4 CPU cores
- 8 GB RAM
- 50 GB free storage for images and data volumes
- AMD64 or ARM64 architecture
- Docker Engine 20.10.10 or newer, Docker Compose plugin and Git

On Linux, check the kernel memory-map limit:

```bash
sysctl vm.max_map_count
```

Wazuh documents a minimum of `262144`. If your value is lower, apply the setting:

```bash
sudo sysctl -w vm.max_map_count=262144
```

To persist it across reboot:

```bash
printf '%s\n' 'vm.max_map_count=262144' | sudo tee /etc/sysctl.d/99-wazuh-max-map-count.conf
sudo sysctl --system
```

Run the repository preflight check:

```bash
bash scripts/linux/check-host.sh
```

## 2. Obtain the official Wazuh Docker deployment

Pin the upstream deployment repository to the release used by this guide:

```bash
git clone https://github.com/wazuh/wazuh-docker.git -b v5.0.0
cd wazuh-docker/single-node
```

Do not copy the generated Wazuh configuration, certificates or credentials into this portfolio repository.

## 3. Prepare the certificate configuration

Download the version-matched certificate tool:

```bash
curl -fsS -o wazuh-certs-tool.sh \
  https://packages.wazuh.com/production/5.x/installation-assistant/wazuh-certs-tool-5.0.0.sh
```

Create `config.yml` in the `wazuh-docker/single-node/` directory:

```yaml
nodes:
  indexer:
    - name: wazuh.indexer
      dns: "wazuh.indexer"
  manager:
    - name: wazuh.manager
      dns: "wazuh.manager"
  dashboard:
    - name: wazuh.dashboard
      dns: "wazuh.dashboard"
```

Generate certificates. Replace the placeholder with the IP address or DNS name that the Windows and Linux agents will use to reach the Wazuh host:

```bash
bash ../tools/utils/deployment/certificates-conf.sh \
  --cert --copy --priv --agent-san <WAZUH_HOST_IP_OR_DNS>
```

If an API client must connect through the Docker host and validate the API certificate, also add `--api-san <WAZUH_HOST_IP_OR_DNS>`. Do not add an API SAN unless required.

Keep a secure backup of the generated `wazuh-ca/` directory. Its private key is sensitive and must never be committed to Git.

## 4. Generate credentials and start the stack

Generate the deployment passwords once, before the first start:

```bash
bash ../tools/utils/deployment/credentials-conf.sh
```

The credentials are written under `config/credentials/`. Store them in a password manager or other secure location. Do not put them in chat, screenshots, Git, or this repository.

Start Wazuh:

```bash
docker compose up -d
```

Check health:

```bash
docker compose ps
```

Wait until the three central services report healthy. If a service does not become healthy, inspect its logs:

```bash
docker compose logs --tail=100 wazuh.manager
docker compose logs --tail=100 wazuh.indexer
docker compose logs --tail=100 wazuh.dashboard
```

## 5. Sign in to the dashboard

Open:

```text
https://<WAZUH_HOST_IP>
```

Sign in as `admin`. Retrieve the generated password from the `WAZUH_INDEXER_ADMIN_PASSWORD` entry in `config/credentials/indexer.env`:

```bash
grep '^WAZUH_INDEXER_ADMIN_PASSWORD=' config/credentials/indexer.env | cut -d= -f2-
```

The browser may warn about the lab certificate because it is not trusted by your workstation. For a private lab, you can import the generated root CA into the analyst workstation's trust store. Do not train yourself to ignore certificate warnings on normal websites.

## 6. Enrol endpoints

Use the Wazuh dashboard's agent deployment workflow to select the operating system and generate the installation instructions. Follow [`endpoint-onboarding.md`](endpoint-onboarding.md). For Docker-based Wazuh 5.x agents, the manager uses port `1517/TCP` for agent connection and enrollment.

For an agent package installation, create a short-lived token (one agent, one hour) from the single-node directory:

```bash
docker compose exec wazuh.manager \
  /var/wazuh-manager/bin/wazuh-manager-authd \
  --create-enrollment-token \
  --address <WAZUH_HOST_IP_OR_DNS> \
  --max-uses 1 --ttl 1h
```

Treat the token as a password. Pass it only to the endpoint installer or enrollment workflow, and do not store it in Git or shell history longer than necessary.

## 7. Routine operations

```bash
# View service status
docker compose ps

# Follow all service logs
docker compose logs -f

# Restart the stack
docker compose restart

# Stop containers but retain volumes and data
docker compose down
```

`docker compose down -v` removes named volumes and Wazuh data. Use it only when you intentionally want to destroy the lab's stored data.

## Security checklist

- [ ] Dashboard HTTPS is reachable only from the analyst workstation / trusted lab subnet.
- [ ] Agent port 1517/TCP is reachable only from lab endpoints.
- [ ] Manager API port 55000 is not exposed to untrusted networks.
- [ ] Wazuh credentials and CA private key are stored outside Git.
- [ ] Enrollment tokens are short-lived and single-use where possible.
- [ ] Host and endpoint clocks are synchronised.
- [ ] Wazuh images and deployment files are obtained from the official upstream project.

## Official reference

See the [Wazuh Docker deployment guide](https://documentation.wazuh.com/current/deployment-options/docker/wazuh-container.html) for current release-specific requirements and troubleshooting. Review it before upgrading the pinned release because commands and file paths can change.
