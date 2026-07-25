---
description: Field reference for the management agent Connectivity page.
---

# Connectivity settings

The Connectivity page shows the fields for all three authentication methods at once. Fill in the ones your method uses and leave the rest empty.

| Setting | When required | Default | Description |
| --- | --- | --- | --- |
| Log file | Always | None | Full path to the management agent log file. The MIM Synchronization Service account must be able to write to this directory. |
| Log level | Always | `Info` | Minimum level logged: `Trace`, `Debug`, `Info`, `Warn`, `Error`, or `Fatal`. |
| Number of days to retain logs | Optional | `30` | Number of daily log files kept. |
| Authentication method | Always | `API token` | `API token`, `OAuth 2.0 (private JWK)`, or `OAuth 2.0 (X.509 certificate)`. |
| API key | API token | None | The Okta API token. MIM stores it as an encrypted parameter. |
| OAuth client ID | Both OAuth methods | None | Client ID of the Okta API Services app. |
| Private JWK file path | Private JWK | None | Fully qualified path to a file holding one private JWK. |
| Certificate thumbprint | X.509 certificate | None | Thumbprint of the signing certificate. Spaces are stripped, so pasting from the certificate dialog is fine. |
| Tenant URL | Always | None | Okta org URL, such as `https://example.okta.com`. |
| HTTP client timeout (seconds) | Optional | `120` | Timeout for a single Okta API request. |

## Tenant URL

This is the Okta org root URL and nothing else:

```text
https://example.okta.com
```

Use HTTPS, and nothing after the hostname. The `-admin` hostname is rejected outright, and with either OAuth method a path, query string, or fragment is rejected as well.

## Log file

Use a stable local path and grant the MIM Synchronization Service account write access to the directory. `Info` is the level to run at. Drop to `Debug` or `Trace` only while reproducing a problem, then put it back.

## The API token has to be re-entered

MIM clears encrypted parameters whenever the page they live on is saved. Every time you edit and save the Connectivity page, you will be asked for the API token again, so keep it where you can get at it.

## What is validated, and when

Saving the page checks that the fields required by the selected method are filled in, and that the tenant URL is a URL.

Everything else is checked when the connector first connects, which is when you retrieve the schema: the client ID, the signing key or certificate, whether the service account can use the private key, and which scopes Okta granted. Retrieve the schema before you build joins or attribute flows, so MIM is showing you the object types and attribute directions you will actually have.

An OAuth service app needs `okta.schemas.read` plus at least one user or group scope before the schema can be retrieved at all. See [Create the OAuth service app](../authentication/oauth-service-app.md).
