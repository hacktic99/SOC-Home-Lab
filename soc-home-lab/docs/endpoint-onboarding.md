# Endpoint onboarding

The lab uses one Windows endpoint and one Linux endpoint. Use disposable VMs on the private lab network.

## 1. Windows endpoint: Wazuh Agent + Sysmon

### Install the Wazuh agent

1. Open the Wazuh Dashboard.
2. Navigate to the agent deployment workflow (Agents management / Deploy new agent; names may vary slightly by release).
3. Select Windows and the appropriate architecture/version.
4. Enter the Wazuh manager address reachable from this VM.
5. Generate a short-lived enrollment token where supported.
6. Run the generated installer command in an elevated PowerShell session.
7. Confirm that the agent appears as active in the dashboard.

Use the current [Wazuh agent installation guide](https://documentation.wazuh.com/current/installation-guide/wazuh-agent/index.html) if the dashboard wizard differs from this outline.

### Install Sysmon

1. Download Sysmon from the official [Microsoft Sysinternals Sysmon page](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon).
2. Extract the download into a folder on the Windows lab VM.
3. Copy `scripts/windows/install-sysmon.ps1` into that folder, or pass the executable path as a parameter.
4. Run PowerShell as Administrator and execute:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\install-sysmon.ps1 -SysmonPath .\Sysmon64.exe
```

The script installs Sysmon with its default configuration. Microsoft documents that the default configuration logs process creation but does not enable network connection monitoring. A separate reviewed Sysmon configuration can be introduced later if more telemetry is required.

### Collect Sysmon events in Wazuh

Open the Wazuh agent configuration file, normally:

```text
C:\Program Files (x86)\ossec-agent\ossec.conf
```

Add the `<localfile>` child block from [`../config/agent-windows-eventchannels.xml`](../config/agent-windows-eventchannels.xml) inside the existing `<ossec_config>` root element. Do not create a second nested `<ossec_config>` element.

Restart the agent from elevated PowerShell:

```powershell
Restart-Service -Name WazuhSvc
Get-Service -Name WazuhSvc
```

Check that events from `Microsoft-Windows-Sysmon/Operational` are visible in Wazuh. The event may be collected without generating an alert; that is expected for ordinary benign process activity.

### Optional: File Integrity Monitoring

Add the Windows `<syscheck>` child block from [`../config/agent-windows-fim.xml`](../config/agent-windows-fim.xml) to the existing agent configuration. Create the watched folder and validate using the exercise in `validation-exercises.md`.

## 2. Linux endpoint: Wazuh Agent + FIM

### Install the agent

Use the dashboard deployment wizard or the current [Wazuh Linux agent installation guide](https://documentation.wazuh.com/current/installation-guide/wazuh-agent/index.html). Select the correct distribution and release, set the manager address and enrol the agent. Confirm that the endpoint is active in the dashboard.

### Configure a dedicated FIM test directory

Add the `<syscheck>` child block from [`../config/agent-linux-fim.xml`](../config/agent-linux-fim.xml) inside the existing `/var/ossec/etc/ossec.conf` `<ossec_config>` root element. The example watches `/var/tmp/soc-lab-watch` only; it does not change the normal system directories monitored by the default policy.

Create the directory and a test file:

```bash
sudo mkdir -p /var/tmp/soc-lab-watch
sudo chown "$USER":"$(id -gn)" /var/tmp/soc-lab-watch
bash scripts/linux/create-fim-test-file.sh
```

Restart the agent:

```bash
sudo systemctl restart wazuh-agent
sudo systemctl status wazuh-agent --no-pager
```

## 3. Verify endpoint health

- The agent is listed in the dashboard and its status is active.
- The endpoint name, OS version and last keep-alive are sensible.
- Windows Sysmon events are collected from the Sysmon Operational channel.
- Linux FIM events are generated for changes under `/var/tmp/soc-lab-watch`.
- Endpoint clocks are synchronised with the Wazuh server.

## 4. Remove an endpoint

Use the Wazuh dashboard or the supported agent removal procedure for the deployed Wazuh version. Avoid deleting agent records directly from the indexer. Uninstall the agent from the endpoint only after recording the lab result you need.
