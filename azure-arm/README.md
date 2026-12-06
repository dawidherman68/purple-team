# Azure Resource Manager

| Rule | What it catches | MITRE | SPL |
|---|---|---|---|
| [Custom role with roleAssignments/write](sigma/azure_custom_role_with_role_assignment_write.yml) | A custom role that lets its holder assign any role, Owner included | T1098.003 | [spl](spl/azure_custom_role_with_role_assignment_write.spl) |
| [Self role assignment](kql/role_self_assignment.kql) (KQL) | A principal assigning a role to itself | T1098.003 | [spl](spl/role_self_assignment.spl) |
| [Privileged role assignment removed](sigma/azure_privileged_role_assignment_removed.yml) | Owner / User Access Admin / RBAC Admin removed, possible admin lockout | T1531, T1098.003 | [spl](spl/azure_privileged_role_assignment_removed.spl) |
| [Backup restore point SAS URI by user](sigma/azure_backup_restore_point_sas_uri_by_user.yml) | A human pulling SAS URIs for VM backup data instead of the Azure Backup service | T1530 | [spl](spl/azure_backup_restore_point_sas_uri_by_user.spl) |

## Notes

- Role details live in `properties.requestbody` and `properties.responseBody`. Make sure your SIEM keeps and parses them, or these rules see nothing.
- The Activity Log does not carry role names, only role definition IDs. The removal rule matches the built-in IDs.
- Self assignment needs a comparison of two fields in one event. Sigma cannot do that, so it is KQL and SPL only.

Background: [Own the Owner: bypassing role conditions](https://medium.com/@matanb707/own-the-owner-bypassing-role-conditions-6aaf86409d33).
