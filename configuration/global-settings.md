# Global settings

The Global Parameters page controls which additional group types are imported and how user provisioning and deprovisioning behave.

![The Global Parameters page.](../images/v3/mim-global-parameters.png)

## Include built-in groups

Imports groups with the Okta type `BUILT_IN`. These groups are read-only in this management agent.

## Include app groups

Imports groups with the Okta type `APP_GROUP`. These groups are normally created and managed by another application or directory integration and are read-only in this management agent.

`OKTA_GROUP` groups are always imported when the `group` object type is selected. They can be created, updated, deleted, and have their membership managed.

## User deprovisioning action

This setting applies when MIM exports a user deletion.

### Deactivate

Deactivates the user but does not permanently delete it. The user can be recovered or deleted later in Okta. This is the default.

### Delete

Deactivates and then permanently deletes the user. Permanent deletion cannot be undone. The deletion is confirmed by a later Full Import.

## Activate new users

Activates a user after it is created. If this option is not selected, new users remain in the `STAGED` state.

## Send activation email to new users

Instructs Okta to send an activation email when **Activate new users** is selected. It has no effect when automatic activation is disabled.

Run a Full Import and Full Synchronization after changing group import settings or user deprovisioning behavior.
