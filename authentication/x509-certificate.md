# OAuth with an X.509 certificate

This guide will take you through preparing a certificate, creating the public JWKS required by Okta, creating the Okta service app, and configuring MIM.

At the end of this process you will have:

* A certificate with a private key available to the MIM Synchronization Service account
* A public JWKS file to add to Okta
* An Okta API Services app with the required scopes and role
* The client ID and certificate thumbprint configured in MIM

## Step 1: Do you already have a certificate?

If you do not have a certificate, continue to [Step 2: Create a certificate](#step-2-create-a-certificate).

If you already have a certificate, go to [Step 3: Use an existing certificate](#step-3-use-an-existing-certificate).

The certificate can be self-signed or issued by a certificate authority. It must have a private key and meet the requirements in this guide.

Okta does not receive or validate the certificate. The management agent uses the certificate to access its private key, while Okta receives only the matching public key in JWK format.

## Step 2: Create a certificate

### Choose a certificate store

The management agent checks these stores in order:

1. `CurrentUser\My` for the account running the MIM Synchronization Service
2. `LocalMachine\My`

Use `CurrentUser\My` when the MIM Synchronization Service account has a Windows profile and the certificate will be owned by that account. Run the certificate-creation command in the context of the service account. A key created by that account normally requires no additional private-key permissions.

Use `LocalMachine\My` when the certificate needs to be available machine-wide, the service account cannot have a user profile, or the cryptographic provider requires the machine store. The MIM Synchronization Service account must be granted access to the private key after the certificate is created.

If you cannot start PowerShell as the service account, as is commonly the case with a group managed service account, use `LocalMachine\My` and grant that account access to the private key.

Whichever store you choose, the certificate must be installed on the MIM server that runs the management agent.

### Load the PowerShell tools

Download [OktaManagementAgentKeys.ps1](../scripts/OktaManagementAgentKeys.ps1) to the MIM server, review it, and load it into PowerShell:

```powershell
. .\OktaManagementAgentKeys.ps1
```

Create the output directory before running the examples. The script will not create a missing directory.

If the output file already exists, remove it or add `-Force` to the command to replace it.

### Create an RSA certificate

The following command creates a non-exportable 3072-bit RSA certificate in `CurrentUser\My` and writes its public JWKS to `C:\Temp`:

```powershell
$result = New-OktaManagementAgentCertificate `
    -Subject 'CN=Lithnet Okta Management Agent' `
    -KeyType RSA `
    -RsaKeyLength 3072 `
    -StoreLocation CurrentUser `
    -OutputPath 'C:\Temp\okta-ma-public.jwks.json'

$result | Format-List Thumbprint, StoreLocation, JwksPath
```

To create the certificate in `LocalMachine\My`, open PowerShell as an administrator and change `-StoreLocation`:

```powershell
$result = New-OktaManagementAgentCertificate `
    -Subject 'CN=Lithnet Okta Management Agent' `
    -KeyType RSA `
    -RsaKeyLength 3072 `
    -StoreLocation LocalMachine `
    -OutputPath 'C:\Temp\okta-ma-public.jwks.json'
```

Open the certificate in **Certificates (Local Computer)**, select **All Tasks** > **Manage Private Keys**, and grant the MIM Synchronization Service account read access.

### Create an EC certificate

The following command creates a P-256 certificate:

```powershell
$result = New-OktaManagementAgentCertificate `
    -Subject 'CN=Lithnet Okta Management Agent' `
    -KeyType P-256 `
    -StoreLocation CurrentUser `
    -OutputPath 'C:\Temp\okta-ma-public.jwks.json'
```

`P-384` and `P-521` are also supported. Change `-StoreLocation` to `LocalMachine` if required, then grant the service account access to the private key.

### Create a TPM-backed certificate

Windows exposes a TPM through the Microsoft Platform Crypto Provider. The following command creates a non-exportable RSA key using that provider:

```powershell
$result = New-OktaManagementAgentCertificate `
    -Subject 'CN=Lithnet Okta Management Agent TPM' `
    -KeyType RSA `
    -RsaKeyLength 2048 `
    -StoreLocation CurrentUser `
    -Provider 'Microsoft Platform Crypto Provider' `
    -OutputPath 'C:\Temp\okta-ma-public.jwks.json'
```

The same certificate-store rule applies to a TPM-backed key: run the example as the MIM Synchronization Service account, or change the store to `LocalMachine` and grant the service account access to the key.

For an HSM or smart card, create or enroll the certificate using the provider's tools. Confirm that the MIM Synchronization Service account can use the key without an interactive prompt, then follow the existing-certificate path below.

The certificate and public JWKS are ready. Continue to [Step 4: Create the Okta service app](#step-4-create-the-okta-service-app).

## Step 3: Use an existing certificate

### Check the certificate

The certificate must:

* Be within its validity period
* Have an associated private key
* Permit digital signatures when a Key Usage extension is present
* Use RSA with at least 2048 bits, or ECDSA with P-256, P-384, or P-521
* Allow the MIM Synchronization Service account to use the private key

Install the certificate in the service account's `CurrentUser\My` store or in `LocalMachine\My`. If it is installed in `LocalMachine\My`, grant the MIM Synchronization Service account access to the private key.

### Create the public JWKS

Load the PowerShell tools:

```powershell
. .\OktaManagementAgentKeys.ps1
```

Use the certificate thumbprint to create the public JWKS:

```powershell
ConvertTo-OktaPublicJwks `
    -Thumbprint '0123456789ABCDEF0123456789ABCDEF01234567' `
    -OutputPath 'C:\Temp\okta-ma-public.jwks.json'
```

The thumbprint form checks the account running PowerShell's `CurrentUser\My` store before `LocalMachine\My`. This matches the management agent when PowerShell is running as the MIM Synchronization Service account.

If you are running PowerShell as a different account, provide the certificate directly from the required store:

```powershell
Get-Item 'Cert:\LocalMachine\My\0123456789ABCDEF0123456789ABCDEF01234567' |
    ConvertTo-OktaPublicJwks -OutputPath 'C:\Temp\okta-ma-public.jwks.json'
```

The script writes only the public key to the JWKS file. The private key remains in the certificate store or hardware provider.

Open the output file before continuing and confirm that it contains a `keys` collection with the expected `kid` and `alg`. The `kid` is the certificate thumbprint. The file must not contain a private `d` value.

## Step 4: Create the Okta service app

Open [Create the OAuth service app](oauth-service-app.md) and follow the walkthrough.

When the Okta guide asks for the public key, open `C:\Temp\okta-ma-public.jwks.json` and add its contents to the app. Do not export or upload a PFX file. Record the client ID when the app is created.

Return to this page after the public key, OAuth scopes, and administrative role have been configured.

## Step 5: Configure MIM

On the management agent Connectivity page:

1. Select **OAuth 2.0 (X.509 certificate)**.
2. Enter the Okta app client ID in **OAuth client ID**.
3. Enter the certificate thumbprint in **Certificate thumbprint**.
4. Enter the Okta organization URL in **Tenant URL**.
5. Complete the log and timeout settings.
6. Save the page.

![Connectivity settings for X.509 certificate authentication.](../images/v3/mim-connectivity-x509.png)

Only **OAuth client ID** and **Certificate thumbprint** are used for authentication when this method is selected. The API key and private JWK file path fields do not apply.

The certificate thumbprint is also the JWK `kid`. Use the thumbprint reported by `New-OktaManagementAgentCertificate` or shown on the certificate.

The management agent removes spaces from the entered thumbprint, then searches the MIM Synchronization Service account's `CurrentUser\My` store followed by `LocalMachine\My`.

## Step 6: Retrieve the schema

Retrieve the management agent schema. The user and group object types shown by MIM should match the scopes granted to the Okta service app.

If schema retrieval fails, see [X.509 certificate troubleshooting](../administration/troubleshooting.md#x509-certificate).

Continue with [Create the management agent](../installation/create-the-management-agent.md) to select object types, attributes, and configure synchronization rules.
