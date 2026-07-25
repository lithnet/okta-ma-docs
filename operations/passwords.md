# Set up password management

The management agent can set a user's password, change a password when the current password is supplied, and provide a password during user creation.

## Step 1: Complete normal user synchronization

Configure and test user imports before enabling password management.

Confirm that the source and Okta connectors are joined through the intended metaverse object and that the Okta connector uses the correct user `id`.

## Step 2: Configure Okta access

For OAuth authentication:

1. Grant `okta.users.manage` to the service app.
2. Assign the user and credential permissions required for the selected password operations.
3. Make sure the target users are included in the app's resource set.

For API-token authentication, make sure the account that created the token can perform the required password operations for the target users.

Okta password policy, user status, authentication provider, and profile mastering must also permit the operation.

## Step 3: Configure MIM password synchronization

Configure the MIM password-management infrastructure for the source system. For Active Directory password synchronization, configure PCNS on the required domain controllers.

Enable password synchronization in MIM and select the source and Okta management agents.

MIM password synchronization is one-way. Configure one authoritative password source.

See Microsoft's [MIM password-management documentation](https://learn.microsoft.com/en-us/microsoft-identity-manager/infrastructure/mim2016-password-management) for MIM and PCNS configuration.

## Step 4: Choose the required operations

### Set password

MIM supplies a new password without the current password. Use this for password reset and password synchronization.

### Change password

MIM supplies the current and new passwords. Okta validates the current password and applies the user's password policy.

### Password during user creation

Select and flow the encrypted export-only `export_password` attribute if MIM will provide the initial password when creating a user.

If no password is supplied, the user is created using the configured Okta authentication provider.

## Step 5: Test password management

1. Select a non-production user joined to the correct Okta connector.
2. Test the required set or change operation.
3. Confirm that MIM reports success.
4. Confirm that the new password works according to the Okta sign-in and password policy.
5. Test a known policy failure and confirm that the error is visible to the operator.

If a password is rejected, check the Okta password policy, user status, authentication provider, service app or token permissions, and the current password where applicable.
