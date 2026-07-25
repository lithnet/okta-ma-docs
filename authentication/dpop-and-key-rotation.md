---
description: Require DPoP for the service app, and replace an OAuth signing key or certificate without an outage.
---

# DPoP and key rotation

## Requiring DPoP

The management agent supports DPoP, and no configuration is needed in MIM to use it. To require it for the service app:

1. Open the service app in the Okta Admin Console.
2. On the **General** tab, under **General Settings**, edit **Proof of possession**.
3. Enable **Require Demonstrating Proof of Possession (DPoP) header in token requests**.
4. Save the app.

![Requiring DPoP proofs for the service app.](../images/v3/okta-dpop-setting.png)

Okta's [DPoP documentation](https://developer.okta.com/docs/guides/dpop/) describes the setting.

## Replacing a signing key

An Okta service app can hold several public keys at once, and each client assertion names the key that signed it through its `kid`. This is what makes a clean changeover possible: register the new key alongside the old one, switch MIM over, confirm it works, and only then remove the old key.

This applies equally to a private JWK and to an X.509 certificate. A renewed certificate normally has a new key pair, which means a new thumbprint and a new `kid`, so renewing a certificate is the same process as replacing one.

You'll need a Super Administrator account to edit the app's keys, the same as when the OAuth scopes were granted.

### Step 1: Create the replacement key

For a private JWK, create a new key pair and keep the public half. See [OAuth with a private JWK](private-jwk.md#step-1-get-a-key-pair).

For a certificate, create or enroll the replacement and export its public JWK. See [OAuth with an X.509 certificate](x509-certificate.md#step-2-create-the-certificate).

Give the new private JWK a `kid` that differs from the old one. A certificate does this for you, because the `kid` is its thumbprint.

Do not change the MIM configuration yet.

### Step 2: Add the new public key to Okta

1. Open the service app in the Okta Admin Console.
2. On the **General** tab, in **Client Credentials**, select **Edit**.
3. In **Public keys**, select **Add** and paste the new public JWK.
4. Leave the old key in place.
5. Save.

The app now holds both keys and accepts assertions signed by either.

### Step 3: Point MIM at the new key

On the Connectivity page, update the **Private JWK file path** or the **Certificate thumbprint**, then save the management agent.

### Step 4: Test

1. Retrieve the schema.
2. Run a controlled import.
3. If the management agent exports, run a controlled export and a confirming import.

If anything fails, put the old path or thumbprint back on the Connectivity page. The old key is still registered in Okta, so the management agent starts working again immediately.

### Step 5: Retire the old key

1. Remove the old public key from the service app.
2. Delete or archive the old private key according to your key retention policy. For a certificate, remove it from the store on the MIM server once you are sure nothing else uses it.
