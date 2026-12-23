# Architecture and design

## Goal

Build a small, segmented SOC environment that demonstrates end-to-end telemetry collection and investigation without connecting test activity to production systems.

## Logical design

```mermaid
flowchart TB
  subgraph LAB[Private / host-only virtual network]
    subgraph ENDPOINTS[Monitored endpoints]
      W[Windows 11 VM\nWazuh Agent\nSysmon + Windows Event Logs]
      L[Ubuntu / RHEL VM\nWazuh Agent\nAuthentication logs + FIM]
    end
    subgraph CORE[Wazuh single-node deployment]
      M[Manager\nCollection + analysis]
      X[Indexer\nSearchable security data]
      D[Dashboard\nAnalyst interface]
      M --> X --> D
    end
    A[Analyst workstation] -->|HTTPS 443| D
    W -->|Agent connection 1517/TCP for 5.x| M
    L -->|Agent connection 1517/TCP for 5.x| M
  end
```

## Component responsibilities

- **Wazuh Agent:** collects configured endpoint telemetry and securely forwards it to the manager.
- **Wazuh Manager:** receives and analyses events, evaluates security content and manages enrolled agents.
- **Wazuh Indexer:** stores and indexes data for search and analysis.
- **Wazuh Dashboard:** provides the analyst interface for endpoint status, findings and investigation.
- **Sysmon:** produces detailed Windows system activity events. Sysmon records telemetry; it does not independently analyse events or prevent activity.

## Network boundaries

Keep all endpoints and the Wazuh host on a dedicated virtual network. Allow only the traffic needed between the agent VMs and Wazuh host, plus HTTPS from the analyst workstation.

For the Wazuh 5.x Docker deployment, the documented ports include:

| Port | Purpose | Lab guidance |
|---|---|---|
| 443/TCP | Dashboard HTTPS | Allow only from your analyst workstation / trusted management subnet |
| 1517/TCP | Wazuh 5.x agent connection and enrollment | Allow from monitored lab endpoints |
| 1514/TCP | Wazuh 4.x agent connection | Do not expose unless you have a legacy 4.x agent |
| 1515/TCP | Wazuh 4.x agent enrollment | Do not expose unless you have a legacy 4.x agent |
| 55000/TCP | Wazuh manager API | Keep private; avoid publishing it to untrusted networks |

The upstream Docker stack publishes ports on all host interfaces by default. Review its Compose port bindings and host firewall before starting the stack. If API access from outside the Docker network is unnecessary, remove the published API port or bind it to loopback as described in the upstream guide.

## Trust boundaries and assumptions

- The hypervisor, host OS and lab administrator are trusted for this exercise.
- Endpoints are disposable and contain no personal or business data.
- The Wazuh server is a lab system; no production logs are ingested.
- System clocks are synchronised so event timelines can be correlated.
- The Docker host IP/DNS name used by agents is stable and included in the manager certificate SAN during certificate generation.

## Limitations

This is a single-node learning deployment with no high availability, disaster recovery automation, formal retention policy, external threat-intelligence integration or production access governance. The design does not replace a production security architecture review.
