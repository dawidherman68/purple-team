# Multi-cloud: one attack, three clouds

Article: [How I approached MCRTA: one attack, three clouds](link)

Every cloud falls to the same idea. A public app is tricked (SSRF, RCE, injection) into asking the **instance metadata service** for the machine's identity. That identity is a temporary credential, and the attacker uses it on the cloud control plane.

```
Public web app  (SSRF / RCE / injection)
      │
      ▼
Metadata service  169.254.169.254    ← only reachable from inside the VM
      │
      ▼
Temporary credential  (IAM role / managed identity / service account token)
      │
      ▼
Cloud control plane  ──►  enumerate  ──►  loot or escalate
```

## Rules

| Cloud | Rule | MITRE | Sigma | SPL |
|---|---|---|---|---|
| AWS | AdministratorAccess attached to a role | T1098.003 | [yml](sigma/aws_admin_policy_attached_to_role.yml) | [spl](spl/aws_admin_policy_attached_to_role.spl) |
| Azure | New secret on an app or service principal | T1098.001 | see [azure-entra](../azure-entra/sigma/azure_app_credentials_added.yml) | see [azure-entra](../azure-entra/spl/02_app_credentials_added.spl) |
| GCP | Role added via SetIamPolicy (with the delta) | T1098.003 | [yml](sigma/gcp_role_added_via_setiampolicy.yml) | [spl](spl/gcp_role_added_via_setiampolicy.spl) |
| Linux host | Web process reaching the metadata IP | T1552.005 | [yml](sigma/linux_web_process_imds_access.yml) | [spl](spl/linux_web_process_imds_access.spl) |

## The rule idea that covers all three

```
event  = cloud control plane call
caller = machine identity (assumed role / managed identity / service account)
IF caller_ip NOT IN (provider ranges OR my cloud CIDRs) THEN alert
```

A machine credential is meant to be used only from inside the cloud. From a home IP, a VPS or Tor, it is stolen.

## Logging you need (off by default)

- **AWS:** CloudTrail data events for S3 object reads.
- **Azure:** diagnostic settings to export `AuditLogs` and `SignInLogs`.
- **GCP:** Data Access logs for bucket reads and `GetIamPolicy`.

## Prevention

- AWS: enforce IMDSv2.
- All clouds: least privilege for machine identities. A workload identity should never be able to edit its own permissions.
