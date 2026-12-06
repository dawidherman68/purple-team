# 2. Authentication and tokens

In Azure the token is everything. Know how to get one, read it and reuse it.

## Log in

### User
```bash
az login
az login --allow-no-subscriptions        # user without any subscription
az login --use-device-code               # headless, or device code flow tests
```
`--allow-no-subscriptions` is the one people forget. Without it you get an error and think the creds are bad.

**Detect:** `SigninLogs`. Device code flow shows as `AuthenticationProtocol = deviceCode`. Rule: [azure-entra/sigma/azure_signin_device_code_flow.yml](../../azure-entra/sigma/azure_signin_device_code_flow.yml)

### Service principal with a secret
```bash
az login --service-principal -u <APP_ID> -p=<SECRET> --tenant <TENANT> --allow-no-subscriptions
```
Use `-p=<SECRET>` with an equals sign. Secrets that start with `-` otherwise get parsed as a flag.

```powershell
$cred = New-Object PSCredential("<APP_ID>", (ConvertTo-SecureString "<SECRET>" -AsPlainText -Force))
Connect-AzAccount -ServicePrincipal -Credential $cred -Tenant <TENANT>
```

**Detect:** `AADServicePrincipalSignInLogs`, `clientCredentialType = clientSecret`. Watch for a new IP per service principal. Query: [azure-entra/kql](../../azure-entra/kql/)

### Managed identity from inside a VM
```bash
az login --identity
```

## Get tokens

### From an existing session
```bash
az account get-access-token --resource https://graph.microsoft.com --query accessToken -o tsv
az account get-access-token --resource https://management.azure.com/ --query accessToken -o tsv
az account get-access-token --resource https://vault.azure.net --query accessToken -o tsv
az account get-access-token --resource https://storage.azure.com/ --query accessToken -o tsv
```
One token per audience: Graph (Entra ID), ARM (resources), Key Vault data, Storage data.

```powershell
$t = (Get-AzAccessToken -ResourceUrl https://graph.microsoft.com).Token
if ($t -is [securestring]) { $t = $t | ConvertFrom-SecureString -AsPlainText }   # newer Az versions
```

### From the VM metadata service (IMDS)
```bash
curl -s -H "Metadata: true" \
  "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https://management.azure.com/"
```
Only works from inside the VM, which is why SSRF and RCE are so valuable.

### From an App Service or Function
```bash
curl -s "$IDENTITY_ENDPOINT?resource=https://management.azure.com/&api-version=2019-08-01" \
  -H "X-IDENTITY-HEADER: $IDENTITY_HEADER"
```

**Detect:** token theft itself is quiet. Catch the use: a managed identity token used from an IP that is not Azure. Rule: [azure-entra/kql/05_mi_token_outside_azure.kql](../../azure-entra/kql/05_mi_token_outside_azure.kql). On the host, a web process reaching `169.254.169.254`: [multi-cloud/sigma/linux_web_process_imds_access.yml](../../multi-cloud/sigma/linux_web_process_imds_access.yml)

## Use a stolen token

### Az PowerShell
```powershell
Connect-AzAccount -AccessToken $armToken -AccountId <UPN_OR_APP_ID>
Connect-AzAccount -AccessToken $armToken -MicrosoftGraphAccessToken $graphToken -AccountId <UPN>
```

### Microsoft Graph PowerShell
```powershell
Connect-MgGraph -AccessToken ($graphToken | ConvertTo-SecureString -AsPlainText -Force)
```

### Raw REST (works everywhere)
```bash
curl -s -H "Authorization: Bearer $GTOK" https://graph.microsoft.com/v1.0/me
curl -s -H "Authorization: Bearer $ATOK" "https://management.azure.com/subscriptions?api-version=2022-12-01"
```

### Always decode first
Check `aud` (which API), `scp` (delegated scopes) or `roles` (app permissions), and `exp`. A token for the wrong audience gives a confusing 401. See [00-setup.md](00-setup.md).
