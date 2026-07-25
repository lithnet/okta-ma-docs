# Set up user management

This guide will take you through adding users to the management agent and configuring user imports and exports.

## Step 1: Choose import-only or management access

For OAuth authentication, grant one of these scopes to the Okta service app:

* `okta.users.read` to import users without exporting changes
* `okta.users.manage` to import, create, and update users

The service app also needs an administrative role and resource set that covers the users and operations MIM will manage. Add lifecycle and credential permissions if MIM will manage user status or passwords.

After changing scopes, retrieve the MIM schema again.

API-token authentication displays the full user schema. The token account must have access to the users and operations selected in MIM.

## Step 2: Select the user object type and attributes

Select the `user` object type in the management agent.

The `id` attribute is mandatory. Select the Okta base and custom attributes required by the MIM solution.

The standard Okta user profile commonly requires `login`, `email`, `firstName`, and `lastName` when creating a user, but requirements can be changed in the Okta profile. Open **Directory** > **Profile Editor**, select the Okta user profile, and confirm every required base and custom attribute before configuring provisioning flows.

Use `suspended` if MIM will suspend and unsuspend users. Do not create an outbound flow for `status`.

Select `availableFactors` and `enrolledFactors` only if MIM needs that information. Each selected factor attribute increases import time.

## Step 3: Configure joins and projections

Configure the join and projection rules required by the MIM design.

The Okta `id` is the connector anchor. Do not use login or email as an anchor because these values can change.

If `managerId` is selected, configure it as a reference to another Okta user. The referenced manager must already be present in the connector space.

## Step 4: Configure outbound attribute flows

If MIM will manage users, configure outbound flows for the writable Okta profile attributes.

Make sure every required Okta profile attribute receives a value during provisioning. The attribute directions shown by MIM are taken from the Okta user schema.

When provisioning a user, use any unique temporary distinguished name, such as a GUID. The management agent replaces it with the Okta `id` after creation.

## Step 5: Configure new-user behavior

On the Global Parameters page:

* Select **Activate new users** if users should be activated after creation.
* Select **Send activation email to new users** if Okta should send the activation email.

If automatic activation is not selected, new users remain in the `STAGED` state.

## Step 6: Configure deprovisioning

Configure MIM to stage a connector deletion when a user should be deprovisioned.

Choose the **User deprovisioning action** on the Global Parameters page:

* **Deactivate** leaves the user in Okta in a deactivated state.
* **Delete** deactivates and then permanently deletes the user.

A permanently deleted user is confirmed by a Full Import.

## Step 7: Configure password management

If MIM will set or synchronize passwords, follow [Set up password management](passwords.md).

MIM can also provide the encrypted `export_password` attribute when creating a user.

## Step 8: Test user management

1. Run Full Import and Full Synchronization.
2. Confirm that the expected users and attributes are present.
3. Test a profile update.
4. If enabled, test user creation, activation, suspension, deprovisioning, and password operations.
5. Run a confirming import after each export.

If a create reports an error, check Okta before retrying. The user may have been created before a later activation or suspension action failed.
