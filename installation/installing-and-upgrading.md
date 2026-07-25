---
description: Install the management agent on a MIM Synchronization Service server, or upgrade an existing installation.
---

# Installing and upgrading

Download the MSI from the [releases page](https://github.com/lithnet/okta-managementagent/releases) and run it on the MIM Synchronization Service server, signed in as a local administrator. Confirm the [system requirements](system-requirements.md) first.

## Install

1. Close Synchronization Service Manager.
2. Run the MSI as an administrator and complete the wizard.
3. Restart the MIM Synchronization Service.

Then confirm the management agent type is registered:

1. Open Synchronization Service Manager and select **Management Agents**.
2. Select **Create** and look for **Okta (Lithnet)** in the list.
3. Cancel the wizard.

![The Okta (Lithnet) management agent type in Synchronization Service Manager.](../images/v3/mim-create-management-agent.png)

If it is not listed, close and reopen Synchronization Service Manager, then restart the MIM Synchronization Service.

Next, prepare Okta using the guide for your [authentication method](../authentication/choosing-an-authentication-method.md), then continue with [Creating the management agent](../configuration/creating-the-management-agent.md).

## Upgrade

Existing management agents upgrade in place, including ones created with version 2. Do not delete and recreate a management agent unless the release notes tell you to.

Before you start, read the release notes for the target version and note the version you are upgrading from.

{% hint style="warning" %}
If the management agent uses API-token authentication, keep the current token handy. MIM requires every encrypted parameter to be re-entered whenever its configuration page is saved, so you'll need the token again the first time you save the Connectivity page.
{% endhint %}

1. Stop any scheduled run profiles that use the management agent.
2. Close Synchronization Service Manager and stop the MIM Synchronization Service.
3. Run the new MSI as an administrator and complete the wizard.
4. Start the MIM Synchronization Service and reopen Synchronization Service Manager.
5. Apply any version-specific steps from the release notes. Retrieve the schema if the release changed object types or attributes.

Validate the upgrade before resuming the schedule: run Full Import, check errors and object counts, run Full Synchronization, and review the pending exports.
