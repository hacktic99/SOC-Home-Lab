# Troubleshooting

## Wazuh containers do not become healthy

- Check `docker compose ps` and `docker compose logs --tail=150 <service>`.
- Confirm the host meets the CPU, RAM and disk requirements.
- Confirm `vm.max_map_count` is at least `262144` on a Linux Docker host.
- Confirm the certificate generation and credential generation steps completed before the first start.
- Check for port conflicts. The Wazuh Docker stacks publish 443, 1514, 1515, 1517 and 55000; do not run single-node and multi-node stacks at the same time on the same host.

## Dashboard is not reachable

- Confirm `wazuh.dashboard` is healthy.
- Open `https://<WAZUH_HOST_IP>` and confirm the host firewall allows 443/TCP from your analyst workstation.
- Check that another service is not already listening on 443.
- Use the generated admin password from the secure credentials file.
- A lab certificate warning can occur until the generated root CA is trusted by the workstation.

## Agent does not enrol or becomes disconnected

- Confirm the manager address resolves and is reachable from the endpoint.
- For Wazuh 5.x, confirm the network path allows 1517/TCP from the endpoint to the manager.
- Confirm the address used by the endpoint matches an address included in the manager certificate SAN (`--agent-san`).
- Use a fresh, short-lived enrollment token and verify it has not expired or already been used.
- Check endpoint and manager time synchronisation.
- Review the agent log on the endpoint and the manager logs for the specific error.

## Sysmon events are missing

- Confirm Sysmon is installed and its service is running.
- Check Event Viewer under `Applications and Services Logs > Microsoft > Windows > Sysmon > Operational`.
- Confirm the Wazuh agent configuration includes the exact `Microsoft-Windows-Sysmon/Operational` channel and `eventchannel` log format.
- Confirm the XML was added within the existing `<ossec_config>` root element, then restart `WazuhSvc`.
- Confirm the selected Sysmon configuration is generating the event type you are expecting. Default configuration does not enable every optional event type.

## FIM events are missing

- Confirm the exact directory path in `<syscheck>` matches the directory used by the test script.
- Check the agent logs for configuration parsing errors.
- Restart the agent after editing `ossec.conf`.
- Confirm file permissions allow the agent to inspect the target path.
- Start with the dedicated lab folder before adding broader system paths.

## Avoid unsafe troubleshooting shortcuts

Do not disable host firewalls entirely, expose all ports to the internet, turn off certificate validation, or copy credentials into a public issue. Narrow the problem to the specific service, port, certificate or agent setting.
