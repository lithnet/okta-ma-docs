# DPoP and key rotation

## Decide whether Okta should require DPoP

The management agent uses DPoP automatically for OAuth authentication. There is no DPoP setting in MIM and no DPoP key to register in Okta.

The DPoP proof key is separate from the private JWK or X.509 key used to authenticate the service app. The management agent creates and manages the proof key automatically. Continue to rotate the registered service-app signing key using the process below.

If Okta should reject token requests that do not contain a DPoP proof:

1. Open the service app in the Okta Admin Console.
2. Open the **General** tab.
3. In **General Settings**, edit **Proof of possession**.
4. Enable **Require Demonstrating Proof of Possession (DPoP) header in token requests**.
5. Save the app.

![Requiring DPoP proofs for the service app.](../images/v3/okta-dpop-setting.png)

If the Okta setting is disabled, the management agent continues to use DPoP, but Okta does not require every client of the app to use it.

See Okta's [DPoP documentation](https://developer.okta.com/docs/guides/dpop/) for information about the Okta setting.

## Replace an OAuth signing key

Keep the old key working until the replacement has been tested. During the change, the Okta service app contains both public keys.

### Step 1: Create the replacement key

Choose the guide that matches the authentication method:

* For a private key file, create a replacement private JWK and its matching public JWK.
* For a certificate, follow [OAuth with an X.509 certificate](x509-certificate.md) to create or select the replacement certificate and export its public JWKS.

Do not change the MIM configuration yet.

### Step 2: Add the replacement public key to Okta

1. Open the existing service app in the Okta Admin Console.
2. Open the **General** tab and edit **Client Credentials**.
3. Add the replacement public JWK or JWKS.
4. Leave the old public key in the app.
5. Save the app.

After an app has Okta API scope grants, a Super Administrator must rotate its public keys.

### Step 3: Change the MIM configuration

Update the private JWK path or certificate thumbprint on the Connectivity page, then save the management agent.

### Step 4: Test the replacement

1. Retrieve the schema.
2. Run a controlled import.
3. If the management agent exports changes, run a controlled export and a confirming import.
4. Confirm that the runs complete successfully before retiring the old key.

If a test fails, restore the old private JWK path or certificate thumbprint. The old public key is still registered in Okta.

### Step 5: Retire the old key

1. Remove the old public key from the Okta service app.
2. Remove or archive the old private key according to the organization's key-retention policy.

## Renew an X.509 certificate

A renewed certificate normally has a new key pair and thumbprint. Follow the signing-key replacement steps above: add the new public JWK to Okta, change the thumbprint in MIM, test the replacement, and then remove the old public key.

Monitor certificate expiry so the replacement can be completed before the certificate expires.
