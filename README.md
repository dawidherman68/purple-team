# Purple-team

Red to blue. I learn an attack, then I write the detection for it.

I work in detection engineering. This repo is where I turn labs, certs and research into detection rules I can test: Sigma (portable), KQL (Microsoft Sentinel) and SPL (Splunk), each mapped to MITRE ATT&CK.

## What is inside

| Folder | Topic | Rules |
|---|---|---|
| [azure-entra](azure-entra/) | Entra ID: device code phishing, app credentials, role grants, PIM, managed identity tokens | 5 Sigma, 6 KQL, 5 SPL |
| [azure-arm](azure-arm/) | Azure RBAC abuse, backup data access | 3 Sigma, 1 KQL, 4 SPL |
| [multi-cloud](multi-cloud/) | Metadata service credential theft in AWS, Azure and GCP | 3 Sigma, 3 SPL |
| [ai-llm](ai-llm/) | AI agents, RAG poisoning, MCP tool abuse, SSRF through the model | 1 Sigma, 5 SPL, 1 S1QL |
| [threat-hunting-azure](threat-hunting-azure/) | Six hypothesis driven hunts: PRT theft, app persistence, mail and file access, rogue VMs | 1 Sigma, 7 SPL, 2 S1QL |
| [windows](windows/) | Windows lateral movement | 1 Sigma, 1 SPL |
| [simulations](simulations/) | Benign attack telemetry for purple team sessions | 1 scenario |
| [cheatsheets/azure](cheatsheets/azure/) | Azure and Entra ID pentest cheat sheet by attack phase, every technique with its "Detect" line | 7 pages |

## How each topic looks

```
<topic>/
├── README.md   what the attack is, how it works, what to log
├── sigma/      portable rules
├── kql/        Microsoft Sentinel
├── spl/        Splunk
└── s1ql/       SentinelOne Deep Visibility (PowerQuery)
```

## Rule grades

Detections get graded like boulders. The higher the grade, the more the rule has been through.

| Grade | What it means |
|---|---|
| V0 | Idea. Never fired. |
| V3 | Experimental. Fired in my lab against a simulated attack. |
| V6 | Tested against real attack telemetry, false positives documented. |
| V9 | Tuned in a real environment, noise under control. |
| V13 | Survived a week in production without paging anyone at 3 AM. |

Unless a rule says otherwise, everything here is V3. V13 is the same as 8B on the Font scale: my max on the wall, and the goal for every rule.

## Ground rules

- No exam content. No flags, answers, scenarios or course materials. Techniques come from public sources and my own lab.
- Rules are examples to learn from, not production rules. Field names depend on how your logs are collected. Test and tune in your own environment first.
- Found a bug or a better field name? Open an issue.

## Author

Dawid Herman. Climber first, detection engineer and purple teamer second. 7+ years in enterprise SOC.
