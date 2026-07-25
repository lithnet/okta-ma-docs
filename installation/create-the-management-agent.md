# Create the management agent

Complete the authentication guide for the selected method before starting this walkthrough. You should have the Okta organization URL and either an API token or the OAuth client ID and signing-key details ready.

## Step 1: Create the management agent

1. Open MIM Synchronization Service Manager.
2. Select **Management Agents**.
3. Select **Create**.
4. Select **Okta (Lithnet)**.
5. Enter a name and description.

![Creating an Okta management agent in Synchronization Service Manager.](../images/v3/mim-create-management-agent.png)

If the management agent type is not listed, close and reopen Synchronization Service Manager. Restart the MIM Synchronization Service if the product was installed or upgraded while the service was running.

## Step 2: Configure connectivity

Enter the settings for the selected authentication method:

* [API token](../authentication/api-token.md#step-3-configure-mim)
* [Private JWK](../authentication/private-jwk.md#step-4-configure-mim)
* [X.509 certificate](../authentication/x509-certificate.md#step-5-configure-mim)

The tenant URL must be the Okta organization URL, such as `https://example.okta.com`. Do not use the `-admin` hostname.

Enter a log file path that the MIM Synchronization Service account can write to. See [Connectivity settings](../configuration/connectivity.md) for the complete field reference.

## Step 3: Configure global parameters

Choose whether to import `BUILT_IN` and `APP_GROUP` groups. These groups are read-only.

Choose whether a user deletion will deactivate the user or permanently delete it.

Choose whether new users will be activated automatically and whether Okta will send an activation email.

![The Global Parameters page.](../images/v3/mim-global-parameters.png)

See [Global settings](../configuration/global-settings.md) for details.

## Step 4: Select object types

Select `user`, `group`, or both.

With OAuth authentication, only the object types allowed by the granted scopes are displayed. A read scope produces an import-only object type; a manage scope adds the supported export operations. If an expected object type is missing, grant the corresponding read or manage scope in Okta and retrieve the schema again.

![Selecting the user and group object types.](../images/v3/mim-select-object-types.png)

## Step 5: Select attributes

The `id` attribute is mandatory. Select the attributes required by joins, flows, filters, and reporting. Attribute directions are based on the Okta profile mutability and, for OAuth, whether the app has the read or manage scope.

Selecting `availableFactors`, `enrolledFactors`, or group `member` adds API requests during import. Select them only when the MIM solution needs them. See [Schema and attributes](../configuration/schema.md).

![Selecting user profile and factor attributes.](../images/v3/mim-select-user-attributes.png)

## Step 6: Configure anchors

Use `id` as the anchor for both users and groups.

When provisioning a new object, use any unique temporary distinguished name, such as a GUID. The management agent replaces it with the Okta `id` after the object is created.

## Step 7: Configure synchronization rules

Configure connector filters, joins, projections, and attribute flows for the MIM solution.

Do not create an outbound flow for `status`. Use `suspended` for suspension and the global settings for activation and deprovisioning.

Review the object-specific guides before configuring exports:

* [Users](../operations/users.md)
* [Groups and membership](../operations/groups.md)
* [Password management](../operations/passwords.md)

## Step 8: Configure deprovisioning

To deactivate or delete an Okta object, configure MIM to **Stage a delete of the object for the next export run**.

For users, the **User deprovisioning action** global setting determines whether the user is deactivated or permanently deleted.

## Step 9: Create the run profiles

Finish creating the management agent, then follow [Run profiles](../configuration/run-profiles.md) to create the import, synchronization, and export profiles.

Return to [Getting started](getting-started.md#step-6-run-the-first-import) for the first controlled import and synchronization.
