# Purple-team

Red to blue. I learn an attack, then I write the detection for it.

I work in detection engineering. This repo is where I turn labs, certs and research into detection rules I can test: Sigma (portable), KQL (Microsoft Sentinel) and SPL (Splunk), each mapped to MITRE ATT&CK.

## What is inside

| Folder | Topic | Rules |
|---|---|---|
| [azure-entra](azure-entra/) | Entra ID: device code phishing, app credentials, role grants, PIM, managed identity tokens | 5 Sigma, 6 KQL, 5 SPL |
| [azure-arm](azure-arm/) | Azure RBAC abuse, backup data access | 3 Sigma, 1 KQL |
| [windows](windows/) | Windows lateral movement | 1 Sigma |
| [simulations](simulations/) | Benign attack telemetry for purple team sessions | 1 scenario |

More topics are on the way: multi-cloud, AI and LLM applications, threat hunting in Azure.

## How each topic looks

```
<topic>/
├── README.md   what the attack is, how it works, what to log
├── sigma/      portable rules
├── kql/        Microsoft Sentinel
└── spl/        Splunk
```

## Ground rules

- No exam content. No flags, answers, scenarios or course materials. Techniques come from public sources and my own lab.
- Rules are examples to learn from, not production rules. Field names depend on how your logs are collected. Test and tune in your own environment first.
- Found a bug or a better field name? Open an issue.

## Author

Dawid Herman. Climber first, detection engineer and purple teamer second. 7+ years in enterprise SOC.
