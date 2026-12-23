# Screenshots and portfolio evidence

This repository intentionally contains no fabricated screenshots. Add your own evidence after you deploy and validate the lab.

## Recommended screenshots

1. **Architecture:** your final lab network / VM diagram.
2. **Wazuh deployment:** `docker compose ps` showing all three central services healthy. Crop or redact usernames, hostnames and network details if sensitive.
3. **Agent inventory:** dashboard showing the Windows and Linux agents active.
4. **Sysmon telemetry:** a benign process-creation event from the Windows lab endpoint.
5. **Linux FIM:** a file creation or modification event for `/var/tmp/soc-lab-watch/fim-validation.txt`.
6. **Investigation:** a redacted event detail and the short analyst timeline.
7. **Lessons learned:** an example of a tuning change or troubleshooting issue you resolved.

## Storage convention

```text
docs/screenshots/
├── 01-lab-architecture.png
├── 02-wazuh-services-healthy.png
├── 03-agents-active.png
├── 04-sysmon-process-event.png
├── 05-linux-fim-event.png
└── 06-investigation-timeline.png
```

## Evidence handling

- Blur or crop public IP addresses, private host addresses if you prefer not to disclose them, usernames, email addresses, serial numbers, tenant IDs and device names that identify you or your employer.
- Never show passwords, API keys, enrollment tokens, private keys, certificate bundles or recovery codes.
- Avoid screenshots containing personal files, browser tabs or unrelated notifications.
- Use captions that state what the screenshot proves and the test you ran.
- Do not claim an alert was detected unless the screenshot or event export demonstrates it.
