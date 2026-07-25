# Install or upgrade the management agent

Use this guide to install the management agent on a MIM Synchronization Service server or upgrade an existing installation.

## Before you begin

Confirm that the server meets the [system requirements](system-requirements.md).

Sign in with an account that is a local administrator on the MIM Synchronization Service server. Download the required MSI from the [releases page](https://github.com/lithnet/okta-managementagent/releases).

If this is an upgrade, record the installed version and make sure the current management agent configuration is recoverable before continuing. In particular, have the current API token available if the management agent uses API-token authentication.

## Install a new management agent

### Step 1: Run the installer

1. Close Synchronization Service Manager.
2. Run the MSI as an administrator.
3. Complete the installation wizard.
4. Restart the MIM Synchronization Service.

### Step 2: Confirm the installation

1. Open Synchronization Service Manager.
2. Select **Management Agents**.
3. Select **Create**.
4. Confirm that **Okta (Lithnet)** appears in the list of management agent types.
5. Cancel the wizard.

![The Okta (Lithnet) management agent type in Synchronization Service Manager.](../images/v3/mim-create-management-agent.png)

If the management agent type is missing, close and reopen Synchronization Service Manager, then restart the MIM Synchronization Service.

### Step 3: Continue the setup

Complete the guide for the selected [authentication method](authentication.md), then follow [Create the management agent](create-the-management-agent.md).

## Upgrade an existing installation

Existing management agents are upgraded in place, including management agents created with version 2. Do not delete and recreate an existing management agent unless the release notes require it.

### Step 1: Prepare for the upgrade

1. Review the release notes for the target version.
2. Stop scheduled run profiles that use the management agent.
3. Close Synchronization Service Manager.
4. Stop the MIM Synchronization Service.

### Step 2: Install the new version

1. Run the new MSI as an administrator.
2. Complete the installation wizard.
3. Start the MIM Synchronization Service.
4. Reopen Synchronization Service Manager.

### Step 3: Apply configuration changes

Follow any version-specific instructions in the release notes. Retrieve the schema if the release changes object types, attributes, or configuration.

MIM requires encrypted configuration values to be entered again when their configuration page is saved. Have the current API token available before editing and saving an API-token configuration.

### Step 4: Validate the upgrade

1. Run Full Import.
2. Review errors and object counts.
3. Run Full Synchronization.
4. Review pending exports before running Export or resuming the normal schedule.
