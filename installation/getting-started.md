---
description: The order of work, from an empty MIM server to a working import and export.
---

# Getting started

Work through the steps below. Each one links to the page that covers it.

## Step 1: Agree what MIM will manage

Decide whether MIM imports users, groups, or both, and whether it only imports them or also writes back. This decides which OAuth scopes and Okta admin permissions you ask for, so settle it before anyone touches Okta.

[Supported objects and operations](../getting-started/capabilities.md) lists what is available.

## Step 2: Choose an authentication method

Pick one:

* [API token](../authentication/api-token.md), the quickest to stand up
* [OAuth with a private JWK](../authentication/private-jwk.md), when a key file on the MIM server is acceptable
* [OAuth with an X.509 certificate](../authentication/x509-certificate.md), when the private key must be non-exportable or held in hardware

[Choosing an authentication method](authentication.md) compares them in more detail.

## Step 3: Prepare Okta

Follow the guide for the method you chose. This is the Okta administrator's part, and it produces the values MIM needs: either an API token, or a client ID plus a registered public key.

## Step 4: Install the management agent

Check the [system requirements](system-requirements.md), then run the installer. See [Install or upgrade](install-and-upgrade.md).

If the MIM server needs a proxy to reach Okta, do [Configure an HTTP proxy](proxy.md) now.

## Step 5: Create the management agent in MIM

Follow [Create the management agent](create-the-management-agent.md). This covers connectivity, global settings, object types, attributes, joins, flows, and deprovisioning.

The object-specific detail is in [Set up user management](../operations/users.md), [Set up groups and membership](../operations/groups.md), and [Set up password management](../operations/passwords.md).

## Step 6: Create the run profiles

Full Import, Delta Import, Full Synchronization, Delta Synchronization, and Export.

## Step 7: Import, review, then export

1. Run Full Import. Check the object counts and any import errors.
2. Run Full Synchronization. Review the joins, projections, disconnectors, and pending exports.
3. Only when the pending exports look right, run Export.
4. Run Delta Import and Delta Synchronization to confirm the export.

## Step 8: Test each operation you enabled

Test the operations MIM will actually perform: create, update, suspend, unsuspend, deprovision, membership, password. Run a confirming import after each export. Use a full import to confirm a permanent delete.

Then enable the normal schedule, and keep a periodic full import in it so MIM notices objects deleted outside MIM.
