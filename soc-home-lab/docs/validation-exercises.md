# Safe validation exercises

These exercises generate benign activity on disposable lab endpoints. Run them only on systems you own or are authorised to test.

## Exercise 1 — Confirm a Windows Sysmon process event

**Purpose:** verify that Sysmon is running and the Wazuh agent collects its Operational event channel.

1. Confirm the Sysmon service is running.
2. Open an elevated or normal PowerShell session on the Windows lab VM and run a harmless command:

```powershell
Write-Output "SOC-LAB validation $(Get-Date -Format o)"
Get-Process -Name powershell -ErrorAction SilentlyContinue | Select-Object -First 1 Name, Id
```

3. Open Event Viewer and inspect `Applications and Services Logs > Microsoft > Windows > Sysmon > Operational`.
4. Search the Wazuh event view for the endpoint and Sysmon channel around the test timestamp.

**Expected result:** a Sysmon process-creation event is present. It may not create a Wazuh finding because normal PowerShell activity is not automatically suspicious.

## Exercise 2 — Confirm Linux file integrity monitoring

**Purpose:** verify create/modify events from the dedicated FIM path.

1. Confirm `/var/tmp/soc-lab-watch` is configured in the Linux agent's `<syscheck>` block.
2. Run:

```bash
bash scripts/linux/create-fim-test-file.sh
sleep 2
bash scripts/linux/create-fim-test-file.sh
```

3. Review the Wazuh FIM events for the Linux endpoint.

**Expected result:** a file creation and/or modification event for `fim-validation.txt` appears. Exact timing depends on the agent configuration and FIM scan mode.

## Exercise 3 — Confirm Windows file integrity monitoring (optional)

**Purpose:** verify the Windows FIM path.

1. Add the Windows FIM configuration fragment to the agent configuration and restart `WazuhSvc`.
2. Run the script from PowerShell:

```powershell
.\create-fim-test-file.ps1
Start-Sleep -Seconds 2
.\create-fim-test-file.ps1
```

3. Review the FIM events for `C:\SOC-Lab-Watch\fim-validation.txt`.

**Expected result:** a create and/or modification event appears.

## Exercise 4 — Review an authentication failure (optional)

**Purpose:** understand how an unsuccessful SSH authentication is represented in Linux logs.

1. Use a disposable Linux endpoint with SSH server enabled.
2. From another lab VM, make one deliberate attempt using a non-existent test username. Do not automate repeated attempts.

```bash
ssh soc-lab-invalid-user@<LINUX_LAB_IP>
```

3. Cancel if prompted for a password and inspect the Linux authentication log / journal and Wazuh events.

**Expected result:** the endpoint records a failed authentication event. Whether Wazuh creates a finding depends on the active rules and event content.

## Exercise 5 — Build a short incident timeline

Choose one exercise above and create a short timeline containing:

- Test start time and timezone
- Endpoint hostname
- Event source and event timestamp
- Relevant process, user or file path
- Related events within a five-minute window
- Analyst conclusion and supporting evidence

## Results table

Copy this table into `docs/lab-results.md` after running the exercises:

| Exercise | Date/time | Expected result | Actual result | Evidence link | Status |
|---|---|---|---|---|---|
| Windows Sysmon process event | TBD | Event collected | TBD | TBD | Not run |
| Linux FIM create/modify | TBD | FIM event collected | TBD | TBD | Not run |
| Windows FIM create/modify | TBD | FIM event collected | TBD | TBD | Optional / not run |
| SSH authentication failure | TBD | Auth event collected | TBD | TBD | Optional / not run |
