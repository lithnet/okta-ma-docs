---
description: The Global Parameters page, which controls group import and user lifecycle behavior.
---

# Global settings

![The Global Parameters page.](../images/v3/mim-global-parameters.png)

## Include built-in groups

Imports groups of the Okta type `BUILT_IN`. They are read-only.

## Include app groups

Imports groups of the Okta type `APP_GROUP`, the ones created and owned by application and directory integrations. They are read-only.

`OKTA_GROUP` groups are always imported when the `group` object type is selected, and they are the only groups the management agent can create, update, delete, or change the membership of.

Run a Full Import and Full Synchronization after changing either setting, because both change what an import returns.

## User deprovisioning action

This applies when MIM exports a delete for a user. It changes what an import returns as well, so it is worth settling before you design deprovisioning rules.

### Deactivate

The default. The staged delete deactivates the user in Okta but leaves it there, to be reactivated or removed by hand later.

Deactivated users are not presented to MIM at all, so a delta import confirms the delete.

### Delete

The staged delete deactivates the user and then permanently deletes it. There is no undo.

Because deactivated users can be a normal, permanent state under this setting, they are imported like any other user. Only a full import can confirm the permanent delete, since Okta cannot return an object that no longer exists.

{% hint style="warning" %}
The management agent cannot reactivate a deactivated user. Under **Deactivate**, the object leaves the connector space, so a later reprovision is exported as a create, and Okta rejects it because the login is still in use. Reactivate the user in Okta first.
{% endhint %}

## Activate new users

Activates a user immediately after the export creates it. Leave it off and new users stay in the `STAGED` state.

## Send activation email to new users

Has Okta send its activation email to the new user. It only applies when **Activate new users** is selected.
