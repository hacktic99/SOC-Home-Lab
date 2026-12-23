# Publish this project to GitHub

1. Sign in to GitHub and create a new **empty** repository named `SOC-Home-Lab` under your account. Do not initialise it with a README, licence or `.gitignore`, because those files are already in this project.
2. Extract `soc-home-lab-github-ready.zip` on your computer.
3. Open a terminal in the extracted `soc-home-lab` folder and run:

```bash
git init -b main
git add .
git status --short
```

4. Review the staged files. Confirm there are no credentials, private keys, tokens, endpoint log exports or identifying screenshots. Then commit and push:

```bash
git commit -m "Add Wazuh SOC home lab project"
git remote add origin https://github.com/hacktic99/SOC-Home-Lab.git
git push -u origin main
```

If you choose a different repository name or GitHub account, replace the remote URL. If the repository already exists locally, do not run `git init` again; check the existing remotes with `git remote -v` first.

## Suggested GitHub repository settings

- Add a short description: `Defensive SOC home lab using Wazuh, Sysmon, Windows and Linux endpoint telemetry, FIM and incident-response exercises.`
- Add topics: `soc`, `wazuh`, `siem`, `cybersecurity`, `sysmon`, `linux`, `windows`, `incident-response`, `homelab`.
- Keep the repository public only after reviewing every file and screenshot for secrets and personal or employer information.
- Pin the repository to your GitHub profile after you have deployed the lab and added genuine evidence.
