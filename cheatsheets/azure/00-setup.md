# 0. Setup and tooling

Install everything **before** the clock starts. Fighting installs during an exam is wasted time.

### Azure CLI
```bash
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
az extension add --name automation
az extension add --name logic
```
Main tool for ARM and basic Entra. Extensions add `az automation` and `az logic`.

### Az and Microsoft Graph PowerShell
```powershell
Install-Module Az -Scope CurrentUser
Install-Module Microsoft.Graph -Scope CurrentUser
```
Az for resources, Graph for Entra ID objects.

### ROADtools
```bash
pipx install roadrecon
pipx install roadtx
```
`roadrecon` dumps Entra ID into a local database with a web UI. `roadtx` handles tokens and auth flows.

### AzureHound (BloodHound for Azure)
```bash
# download the release binary from github.com/SpecterOps/AzureHound
./azurehound -u "<UPN>" -p "<PASSWORD>" list --tenant "<TENANT>" -o azurehound.json
```
Graph of attack paths. Import the JSON into BloodHound.

### AADInternals and MicroBurst
```powershell
Install-Module AADInternals -Scope CurrentUser
Import-Module .\MicroBurst.psm1
```
Outsider recon (AADInternals) and Azure service discovery (MicroBurst).

### Decode a JWT locally (never paste tokens into websites)
```bash
python3 -c "import sys,json,base64;p=sys.argv[1].split('.')[1];print(json.dumps(json.loads(base64.urlsafe_b64decode(p+'='*(-len(p)%4))),indent=2))" "$TOKEN"
```
Shows `aud`, `scp` / `roles`, `oid`, `upn`, expiry. First thing to check on every new token.

### Bash gotcha
```bash
set +H
```
Turns off history expansion so `!` in passwords and secrets does not break commands.
