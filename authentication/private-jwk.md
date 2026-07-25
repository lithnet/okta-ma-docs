# OAuth with a private JWK

This guide will take you through obtaining a private JWK, creating the Okta service app, storing the key on the MIM server, and configuring MIM.

At the end of this process you will have:

* A private JWK file on the MIM server
* The matching public JWK registered in an Okta API Services app
* The required OAuth scopes and administrative role
* The app client ID and private JWK path configured in MIM

## Step 1: Do you already have a JWK key pair?

If you already have a private and public JWK, continue to [Step 2: Check the private JWK](#step-2-check-the-private-jwk).

If you do not have a key pair, the simplest route is to let Okta generate one while creating the app. Okta generates a 2048-bit RSA key pair and displays the private JWK once. Open [Create the OAuth service app](oauth-service-app.md), choose **Generate new key** in the signing-key step, and save the private JWK when it is displayed.

Bring your own key pair if you need an EC key, a larger RSA key, or an existing key-generation process. Register only its public JWK in Okta and keep the private JWK for the MIM server.

## Step 2: Check the private JWK

The management agent supports these key types:

| Key type | Supported algorithms |
| --- | --- |
| RSA, 2048 bits or larger | `RS256`, `RS384`, `RS512` |
| EC P-256 | `ES256` |
| EC P-384 | `ES384` |
| EC P-521 | `ES512` |

The private JWK must:

* Be a single JWK object, not a JWKS `keys` collection
* Contain the private key values required for signing
* Contain a non-empty `kid`
* Contain a supported `alg`
* Use `sig` if `use` is present
* Include `sign` if `key_ops` is present

The public JWK registered in Okta must use the same `kid`, key type, algorithm, and public key values. It must not contain the private key values.

## Step 3: Store the private JWK

Save the private JWK as UTF-8 JSON at a stable, fully qualified path on the MIM server. The file must be no larger than 65,536 bytes.

For example:

```text
C:\ProgramData\Lithnet\Okta Management Agent\oauth-private.jwk.json
```

Grant the MIM Synchronization Service account read access to the file.

The MIM setting stores the file path, not the contents of the file. Do not paste the JWK JSON into the MIM field.

If you brought your own key pair and have not created the Okta app, follow [Create the OAuth service app](oauth-service-app.md). Add the public JWK during the signing-key step. Return here when the app, scopes, and administrative role have been configured.

## Step 4: Configure MIM

On the management agent Connectivity page:

1. Select **OAuth 2.0 (private JWK)**.
2. Enter the Okta app client ID in **OAuth client ID**.
3. Enter the full path to the private JWK in **Private JWK file path**.
4. Enter the Okta organization URL in **Tenant URL**.
5. Complete the log and timeout settings.
6. Save the page.

![Connectivity settings for private-JWK authentication.](../images/v3/mim-connectivity-private-jwk.png)

Only **OAuth client ID** and **Private JWK file path** are used for authentication when this method is selected. The API key and certificate thumbprint fields do not apply.

## Step 5: Retrieve the schema

Retrieve the management agent schema. The user and group object types shown by MIM should match the scopes granted to the Okta service app.

If schema retrieval fails, see [private JWK troubleshooting](../administration/troubleshooting.md#private-jwk).

Continue with [Create the management agent](../installation/create-the-management-agent.md) to select object types, attributes, and configure synchronization rules.

## Key replacement

See [DPoP and key rotation](dpop-and-key-rotation.md) when the private JWK needs to be replaced.
