# Create the OAuth service app

This guide will take you through creating the Okta API Services app used by both OAuth authentication methods.

The management agent uses Okta's Client Credentials flow with `private_key_jwt` client authentication. Okta does not support a shared client secret for service apps that request Okta management API scopes. See Okta's [service-app OAuth guide](https://developer.okta.com/docs/guides/implement-oauth-for-okta-serviceapp/-/main/) for the corresponding Okta configuration.

## Before you begin

Choose the OAuth key type before creating the app:

* For [X.509 certificate authentication](x509-certificate.md), create or select the certificate and produce its public JWKS first. Return here when the JWKS file is ready.
* For [private JWK authentication](private-jwk.md), you can bring an existing RSA or EC key pair or ask Okta to generate a 2048-bit RSA key pair while creating the app.

## Step 1: Create the application

1. In the Okta Admin Console, open **Applications** > **Applications**.
2. Select **Create App Integration**.
3. Select **API Services**.
4. Enter a name, such as `MIM - Okta Management Agent`.
5. Save the app.
6. Record the **Client ID**.

![Selecting API Services when creating the app integration.](../images/v3/okta-create-api-services-app.png)

![The service app General page, showing the client ID and client authentication method.](../images/v3/okta-service-app-overview.png)

## Step 2: Configure the signing key

Open the app's **General** tab. In **Client Credentials**, select **Edit**, choose **Public key / Private key** as the client authentication method, select **Save**, and confirm the change when prompted.

In **Public keys**, select **Edit** and choose **Save keys in Okta**.

![Configuring public-key client authentication and storing public keys in Okta.](../images/v3/okta-client-credentials-public-key.png)

### Use an existing public key

Use this path for X.509 certificate authentication or when you already have a private JWK key pair.

1. Select **Add** to open **Add a public key**.
2. Paste the public JWK or JWKS.
3. Select **Save**.
4. Save the **Public keys** section if prompted.

For X.509 authentication, paste the contents of the JWKS file created by `OktaManagementAgentKeys.ps1`. Do not upload the certificate or a PFX file.

For private JWK authentication, add the public key that matches the private JWK file. The public and private JWK must use the same `kid`. Check that the value pasted into Okta contains only the public key values.

![Adding a public JWK to the service app.](../images/v3/okta-add-public-key.png)

### Generate a key pair in Okta

Use this path only for private JWK authentication.

1. Select **Add** to open **Add a public key**.
2. Select **Generate new key**.
3. Copy the private JWK when Okta displays it. This is the only time Okta displays the private key.
4. Complete the dialog and save the **Public keys** section.

Okta generates a 2048-bit RSA key pair. Save the private JWK as a single JWK object, not a JWKS `keys` collection. You will place this file on the MIM server later.

## Step 3: Grant OAuth scopes

Open the **Okta API Scopes** tab. Grant `okta.schemas.read`, then grant the scopes that match what MIM will manage.

| MIM requirement | Scope to grant |
| --- | --- |
| Retrieve the MIM schema | `okta.schemas.read` |
| Import users only | `okta.users.read` |
| Import and manage users | `okta.users.manage` |
| Import groups only | `okta.groups.read` |
| Import and manage groups and membership | `okta.groups.manage` |

Grant at least one user or group scope. A manage scope also permits imports, so it does not need the matching read scope.

The scope grants determine what MIM displays when it retrieves the schema:

* No user scope means no `user` object type.
* A user read scope displays import-only user attributes.
* A user manage scope displays the supported user import and export attributes.
* The same rules apply to the group scopes.

Only a Super Administrator can grant Okta API scopes to an app. If the grants change later, retrieve the MIM schema again; MIM schemas do not update automatically.

![The OAuth scopes required for user and group management.](../images/v3/okta-api-scopes.png)

## Step 4: Assign administrative access

Open the app's **Admin Roles** tab and assign a role that covers the objects and operations MIM will manage.

Choose an existing standard administrator role when it matches the connector's required access. Use a custom role and resource set when the connector must be limited to particular users, groups, or operations.

![An administrative role assigned to the service app.](../images/v3/okta-admin-roles.png)

When using a custom role, use the following table as a starting point:

| Connector operation | Custom-role permissions to consider |
| --- | --- |
| Import users | `okta.users.read` |
| Create and update users | `okta.users.manage` |
| Activate, deactivate, suspend, unsuspend, or delete users | The matching `okta.users.lifecycle.*` permissions, or `okta.users.lifecycle.manage` |
| Password operations | The user and credential permissions required by Okta for the selected password operations |
| Import groups | `okta.groups.read` |
| Create, update, or delete groups | `okta.groups.manage` |
| Manage group membership | `okta.groups.members.manage` and `okta.users.groupMembership.manage` |
| Retrieve the user schema | `okta.apps.manage` |

These are administrative-role permissions, not OAuth scope grants. The app needs both the scope and the matching administrative access.

See Okta's [permissions](https://developer.okta.com/docs/api/openapi/okta-management/guides/permissions) and [roles](https://developer.okta.com/docs/api/openapi/okta-management/guides/roles) documentation for the available role options.

## Step 5: Choose whether Okta should require DPoP

The management agent sends DPoP proofs automatically and has no DPoP setting in MIM.

To require every client of this app to use DPoP, open **General Settings**, edit **Proof of possession**, enable **Require Demonstrating Proof of Possession (DPoP) header in token requests**, and save the app. If the checkbox remains disabled, this management agent still uses DPoP, but Okta does not enforce DPoP for other clients of the app.

![Requiring DPoP proofs for the service app.](../images/v3/okta-dpop-setting.png)

## Step 6: Continue with MIM configuration

The Okta app is ready. You should now have:

* The app client ID
* A registered public key
* The required OAuth scopes
* An assigned administrative role
* The matching private JWK file or X.509 certificate on the MIM server

Continue with the guide for the selected method:

* [Configure a private JWK](private-jwk.md#step-4-configure-mim)
* [Configure an X.509 certificate](x509-certificate.md#step-5-configure-mim)
