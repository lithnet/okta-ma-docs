# Set up groups and membership

This guide will take you through adding groups to the management agent and configuring group and membership imports and exports.

## Step 1: Choose import-only or management access

For OAuth authentication, grant one of these scopes to the Okta service app:

* `okta.groups.read` to import groups and membership without exporting changes
* `okta.groups.manage` to import, create, update, and delete groups and manage membership

The service app also needs an administrative role and resource set that covers the required groups and users. Membership exports require both group membership and user group-membership permissions.

After changing scopes, retrieve the MIM schema again.

API-token authentication displays the full group schema. The token account must have access to the groups and operations selected in MIM.

## Step 2: Choose the group types to import

`OKTA_GROUP` groups are always imported when the `group` object type is selected. These are the groups that MIM can manage.

On the Global Parameters page, select either of these options if MIM also needs the groups as read-only reference data:

* **Include built-in groups** imports `BUILT_IN` groups.
* **Include app groups** imports `APP_GROUP` groups created by another application or directory integration.

Do not configure outbound flows or deletion rules for `BUILT_IN` or `APP_GROUP` groups.

## Step 3: Select the group object type and attributes

Select the `group` object type in the management agent.

The `id` attribute is mandatory. Select `name` and `description` if MIM needs the group profile.

Select `member` if MIM needs group membership. Membership import adds a query for each imported group and can significantly increase import time.

## Step 4: Configure joins and projections

Configure the join and projection rules required by the MIM design.

The Okta group `id` is the connector anchor. When provisioning a group, use any unique temporary distinguished name, such as a GUID. The management agent replaces it with the Okta `id` after creation.

## Step 5: Configure outbound attribute flows

For `OKTA_GROUP` groups, MIM can export `name`, `description`, and `member`.

Each `member` value must reference a user connector by its Okta `id`. Make sure user connectors are joined before exporting membership.

Use connector filters and outbound flow scoping to ensure that `BUILT_IN` and `APP_GROUP` groups never receive exports.

## Step 6: Configure deprovisioning

Configure MIM to stage a connector deletion when an `OKTA_GROUP` group should be deleted.

Do not scope `BUILT_IN` or `APP_GROUP` groups for deletion.

A permanently deleted group is detected by a later Full Import.

## Step 7: Test group management

1. Run Full Import and Full Synchronization.
2. Confirm that the expected group types are present.
3. Confirm membership if `member` was selected.
4. If management is enabled, test group creation and a profile update.
5. Test membership addition and removal.
6. Test deletion only after the connector filters and deprovisioning rules have been reviewed.
7. Run a confirming import after each export.

If a create reports an error, check Okta before retrying. The group may have been created before a membership update failed.
