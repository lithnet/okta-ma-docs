# Connectivity settings

## Settings

| Setting | When required | Default | Description |
| --- | --- | --- | --- |
| Log file | Yes | None | Full path to the management agent log file. The MIM Synchronization Service account must be able to write to this location. |
| Log level | Yes | `Info` | Minimum log level: `Trace`, `Debug`, `Info`, `Warn`, `Error`, or `Fatal`. |
| Number of days to retain logs | Optional | `30` | Number of daily log files to retain. |
| Authentication method | Yes | `API token` | Select API token, OAuth private JWK, or OAuth X.509 certificate. |
| API key | API token | None | The Okta API token. MIM stores this value as an encrypted parameter. |
| OAuth client ID | OAuth | None | Client ID of the Okta API Services app. |
| Private JWK file path | Private JWK | None | Full path to a file containing one private JWK. |
| Certificate thumbprint | X.509 | None | Thumbprint of the certificate used to sign OAuth requests. |
| Tenant URL | Yes | None | Okta organization URL, such as `https://example.okta.com`. |
| HTTP client timeout (seconds) | Optional | `120` | Timeout for an Okta API request. |

## Tenant URL

Enter the Okta organization root URL:

```text
https://example.okta.com
```

Do not enter the `-admin` hostname, an authorization server path, or the token endpoint.

## Log file

Use a stable local path and grant the MIM Synchronization Service account write access to its directory. `Info` is suitable for normal operation. Use `Debug` or `Trace` only while investigating a problem.

## OAuth validation

The OAuth service app must have `okta.schemas.read` and at least one supported user or group scope before MIM can retrieve the schema. See [OAuth service app configuration](../authentication/oauth-service-app.md).

The connector validates the client ID, signing key, granted scopes, and key access while retrieving the schema. Retrieve the schema before building joins or attribute flows so MIM presents the object types and attribute directions available to the app.

## Encrypted API token

MIM requires the API token to be entered again when any setting on the Connectivity page is changed. Have the current token available before editing the page.
