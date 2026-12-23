# SOC analyst triage and incident response runbook

This is a lightweight workflow for investigating lab alerts. It is not a substitute for an organisation's approved incident response plan.

## 1. Prepare

- Confirm the alert is from a lab endpoint and note the endpoint owner / purpose.
- Record the dashboard time range and timezone.
- Check endpoint and manager clock synchronisation.
- Assign a case ID such as `SOC-2026-001`.

## 2. Triage

1. **Validate the alert:** identify the detection name, severity, source event and matched fields.
2. **Establish context:** identify the endpoint, logged-on user, business/lab role and expected activity.
3. **Build a timeline:** correlate related endpoint and authentication events before and after the alert.
4. **Assess impact:** determine whether the activity is confined to the disposable lab VM.
5. **Classify:** expected test, benign administrative activity, suspicious activity or confirmed lab incident.

## 3. Containment decision

For this lab, prefer shutting down or disconnecting the disposable VM from the private virtual network when there is a credible concern. Do not run automated firewall blocks or active response actions until you have tested them on a disposable host and documented a rollback.

Never isolate a personal or business device without explicit authorisation.

## 4. Eradication and recovery

- Remove only known test artefacts created by the exercise.
- Revert the VM snapshot if the endpoint is disposable and its state is uncertain.
- Patch or correct a misconfiguration only after understanding the impact.
- Verify the Wazuh agent reconnects and expected telemetry resumes.

## 5. Close the case

Document:

- Summary and severity rationale
- Affected endpoint and user context
- Timeline and evidence references
- Root cause or most likely explanation
- Actions taken and rollback
- Whether the detection worked as expected
- Follow-up tuning, documentation or hardening tasks

## Case note template

```text
Case ID:
Date/time (with timezone):
Analyst:
Endpoint:
Alert / event source:
Summary:
Timeline:
Evidence:
Assessment:
Containment decision:
Remediation / recovery:
Outcome:
Lessons learned:
```
