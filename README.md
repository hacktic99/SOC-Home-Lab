[README.md](https://github.com/user-attachments/files/36759707/README.md)
# SOC Home Lab — Wazuh SIEM/XDR

A documented, defensive Security Operations Centre (SOC) home lab built around **Wazuh**. The lab collects security telemetry from Windows and Linux endpoints, centralises events, supports alert triage, and provides repeatable validation exercises.

> **Portfolio note:** This repository is a build guide and set of lab artefacts. It does not include a prebuilt Wazuh server image, real credentials, endpoint data, or fabricated screenshots. Deploy the lab, run the exercises, and add your own redacted evidence before describing it as completed work.

## Project objectives

- Deploy Wazuh Manager, Indexer and Dashboard as a single-node Docker stack.
- Onboard a Windows endpoint with Sysmon telemetry and a Linux endpoint with security logs and file integrity monitoring (FIM).
- Investigate authentication events, process telemetry, file changes and endpoint configuration findings.
- Document alert triage, evidence collection, containment decisions and lessons learned.
- Build a repeatable lab that can be recreated and safely removed.

## Lab architecture

```mermaid
flowchart LR
    subgraph Endpoints[Isolated lab endpoints]
      WIN[Windows 11 VM\nWazuh Agent + Sysmon]
      LINUX[Ubuntu / RHEL VM\nWazuh Agent + FIM]
    end
    subgraph SIEM[Wazuh single-node stack]
      M[Wazuh Manager]
      I[Wazuh Indexer]
      D[Wazuh Dashboard]
      M --> I --> D
    end
    WIN -->|Encrypted agent connection| M
    LINUX -->|Encrypted agent connection| M
    ANALYST[Analyst workstation] -->|HTTPS 443| D
```

See [`docs/architecture.md`](docs/architecture.md) for design decisions and network boundaries.

## Suggested lab inventory

| Component | Role | Suggested resources |
|---|---|---:|
| Ubuntu Docker host or Linux VM | Wazuh central components | 4 vCPU, 8 GB RAM, 50 GB disk minimum |
| Windows 11 VM | Sysmon and Windows event telemetry | 2 vCPU, 4 GB RAM |
| Ubuntu or RHEL VM | Linux authentication and FIM telemetry | 2 vCPU, 2–4 GB RAM |
| Private virtual network | Isolate lab traffic | Host-only / internal virtual switch |

Wazuh's published single-node Docker minimum is 4 CPU cores, 8 GB RAM and 50 GB storage. More resources improve responsiveness and retention. These are minimums, not a production sizing recommendation.

## Technology stack

- Wazuh 5.x (single-node Docker deployment; this guide pins the upstream Docker repository to `v5.0.0` for reproducibility)
- Docker Engine and Docker Compose
- Windows 11, Sysmon and Windows Event Log
- Ubuntu / RHEL Linux endpoints
- Bash and PowerShell for repeatable lab checks
- MITRE ATT&CK as a common language for describing observed behaviour

## Quick start

1. Read [`docs/architecture.md`](docs/architecture.md) and place the VMs on a private lab network.
2. Prepare a supported Docker host and run the checks in [`scripts/linux/check-host.sh`](scripts/linux/check-host.sh).
3. Follow [`docs/deployment.md`](docs/deployment.md) to deploy Wazuh using the official Wazuh Docker repository.
4. Install agents on Windows and Linux using [`docs/endpoint-onboarding.md`](docs/endpoint-onboarding.md).
5. Run the safe exercises in [`docs/validation-exercises.md`](docs/validation-exercises.md).
6. Record observations using [`docs/incident-response-runbook.md`](docs/incident-response-runbook.md).
7. Capture your own redacted screenshots as described in [`docs/screenshots.md`](docs/screenshots.md).

## Repository layout

```text
soc-home-lab/
├── README.md
├── LICENSE
├── .gitignore
├── config/
│   ├── agent-linux-fim.xml
│   └── agent-windows-eventchannels.xml
├── docs/
│   ├── architecture.md
│   ├── deployment.md
│   ├── endpoint-onboarding.md
│   ├── detection-playbook.md
│   ├── validation-exercises.md
│   ├── incident-response-runbook.md
│   ├── troubleshooting.md
│   └── screenshots.md
└── scripts/
    ├── linux/
    │   ├── check-host.sh
    │   └── create-fim-test-file.sh
    └── windows/
        ├── install-sysmon.ps1
        └── create-fim-test-file.ps1
```

## Example investigation use cases

| Use case | Telemetry | Analyst task |
|---|---|---|
| Repeated failed SSH authentication | Linux authentication logs | Identify source, target account, time window and whether a successful login followed |
| PowerShell process activity | Sysmon process creation / PowerShell event channel | Review process path, command line, parent process and user context |
| Sensitive lab file modified | Wazuh FIM | Identify file, change type, endpoint and timestamp |
| Endpoint configuration drift | Wazuh Security Configuration Assessment | Review failed checks and prioritise remediation |
| New software or process activity | Endpoint inventory and process telemetry | Validate whether activity is expected and authorised |

Detection availability depends on the enabled agent modules, collected channels, Wazuh content version and the endpoint configuration. An ingested event is not necessarily a security alert.

## Safety and scope

- Use disposable VMs and a private/host-only network. Do not expose the dashboard or agent ports to the public internet.
- Only monitor systems you own or are explicitly authorised to administer.
- Use harmless test activity. Do not deploy malware, credential stealers, destructive payloads or unapproved scanning tools.
- Keep credentials, enrollment tokens, certificates, private keys, endpoint logs and identifying screenshots out of Git.
- Do not enable automated blocking / Active Response until you understand the impact and have tested it on a disposable endpoint.
- This project is for learning and portfolio demonstration, not a production SOC design.

## Evidence and project status

The repository contains build instructions and validation scripts. Populate the evidence folder with your own screenshots and add a short `docs/lab-results.md` after successfully completing the exercises. Include the Wazuh version, endpoint operating systems, test date, expected result, actual result and any tuning performed.

## Upstream documentation

- [Wazuh Docker deployment](https://documentation.wazuh.com/current/deployment-options/docker/wazuh-container.html)
- [Wazuh architecture](https://documentation.wazuh.com/current/getting-started/architecture.html)
- [Wazuh agent installation](https://documentation.wazuh.com/current/installation-guide/wazuh-agent/index.html)
- [Wazuh Sysmon log collection use case](https://documentation.wazuh.com/current/user-manual/capabilities/log-data-collection/use-cases.html)
- [Microsoft Sysmon documentation](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon)

## License

This repository's original documentation and scripts are licensed under the MIT License. Wazuh, Sysmon and other third-party products remain subject to their respective licences and terms.
