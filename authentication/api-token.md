# API token authentication

This guide will take you through creating an Okta API token, configuring it in MIM, and testing the connection.

## Step 1: Choose the Okta account

An API token uses the Okta permissions of the account that created it. Choose an account whose administrative access covers the users, groups, and operations that MIM will manage.

Use a dedicated account for the management agent where possible. This keeps the connector's access and token lifecycle separate from an administrator's personal account. The account must remain active for the token to work.

## Step 2: Create the API token

1. Sign in to Okta using the selected account.
2. In the Admin Console, open **Security** > **API** > **Tokens**.
3. Select **Create token**.
4. Enter a name that identifies the MIM server and management agent, such as `MIM01 - Corporate Okta MA`.
5. Copy the token and store it securely. Okta does not display it again.

![Creating a named API token in the Okta Admin Console.](../images/v3/okta-create-api-token.png)

See Okta's [API token documentation](https://help.okta.com/en-us/Content/Topics/Security/API.htm) for token expiry and network-zone settings.

## Step 3: Configure MIM

On the management agent Connectivity page:

1. Select **API token**.
2. Enter the token in **API key**.
3. Enter the Okta organization URL in **Tenant URL**. For example, enter `https://example.okta.com`, not the `-admin` hostname.
4. Complete the log and timeout settings.
5. Save the page.

![Connectivity settings for API-token authentication.](../images/v3/mim-connectivity-api-token.png)

Only **API key** is used for authentication when **API token** is selected. The OAuth client ID, private JWK path, and certificate thumbprint fields do not apply to this method.

MIM stores the API token as an encrypted parameter. If any setting on the Connectivity page changes, the token must be entered again before the page can be saved.

## Step 4: Retrieve the schema

Retrieve the management agent schema. API-token authentication displays the full supported `user` and `group` schema because an API token does not carry OAuth scope grants that the connector can use to shape the schema.

Select only the object types and attributes that the token account is permitted to manage.

If schema retrieval fails, see [API token troubleshooting](../administration/troubleshooting.md#api-token).

Continue with [Create the management agent](../installation/create-the-management-agent.md) to select object types, attributes, and configure synchronization rules.

## Replacing the token

1. Create a replacement token.
2. Enter it on the MIM Connectivity page.
3. Run a controlled import to confirm that it works.
4. Revoke the old token in Okta.
