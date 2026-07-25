# Getting started

This guide will take you through setting up the Okta Management Agent and completing the first import.

## Step 1: Decide what MIM will manage

Decide whether MIM needs to manage users, groups, or both.

For users, decide whether MIM will only import them or will also create, update, suspend, deactivate, delete, or set passwords.

For groups, decide whether MIM will only import them or will also create groups and manage membership. MIM can optionally import Okta built-in groups and groups created by other applications, but these groups are read-only.

Review [supported objects and operations](../getting-started/capabilities.md) before continuing.

## Step 2: Choose an authentication method

Choose one of the following options:

* [API token](../authentication/api-token.md): The shortest setup process. Use this for an existing deployment or when scoped OAuth access is not required.
* [OAuth with a private JWK](../authentication/private-jwk.md): Use this when a private key file can be stored on the MIM server.
* [OAuth with an X.509 certificate](../authentication/x509-certificate.md): Use this when the private key must be non-exportable or stored in a TPM, HSM, smart card, or Windows certificate store.

The [authentication decision guide](authentication.md) provides more detail.

Complete the authentication guide for the selected method before moving to the next step. The guide will take you through the required Okta configuration.

## Step 3: Install the management agent

Confirm that the MIM server meets the [system requirements](system-requirements.md), then follow [Install or upgrade the management agent](install-and-upgrade.md).

After installation, confirm that **Okta (Lithnet)** appears in the Create Management Agent dialog.

## Step 4: Create the management agent

Follow [Create the management agent](create-the-management-agent.md) to:

1. Configure connectivity and authentication
2. Configure user and group behavior
3. Select object types and attributes
4. Configure joins, projections, filters, and attribute flows
5. Configure deprovisioning

With OAuth authentication, the scopes granted to the Okta service app determine which object types and export operations MIM displays.

Use [Set up user management](../operations/users.md), [Set up groups and membership](../operations/groups.md), or both while configuring the object types, joins, attribute flows, and deprovisioning behavior.

## Step 5: Create the run profiles

Create Full Import, Delta Import, Export, Full Synchronization, and Delta Synchronization run profiles. See [Run profiles](../configuration/run-profiles.md).

## Step 6: Run the first import

1. Run Full Import.
2. Review import errors and object counts.
3. Run Full Synchronization.
4. Review joins, projections, disconnectors, deletions, and pending exports.

Do not run the first export until the pending changes have been reviewed.

## Step 7: Test the enabled operations

Test the operations that MIM will use, including create, update, lifecycle, membership, password, and delete operations where applicable.

After each export, run Delta Import and Delta Synchronization to confirm the change. Use a Full Import to confirm a permanent deletion.

Once the tests are complete, enable the normal run schedule. Continue running periodic full imports so MIM can detect objects that were permanently deleted from Okta.
