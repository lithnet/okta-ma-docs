---
description: Compare the three ways the management agent can authenticate to Okta.
---

# Choosing an authentication method

| | [API token](../authentication/api-token.md) | [OAuth, private JWK](../authentication/private-jwk.md) | [OAuth, X.509 certificate](../authentication/x509-certificate.md) |
| --- | --- | --- | --- |
| Okta object needed | An API token | An API Services app | An API Services app |
| Where the credential lives | Encrypted in the MIM configuration | A JSON file on the MIM server | A Windows certificate store, TPM, or HSM |
| Private key can be non-exportable | No | No | Yes |
| Access is scoped | No, it inherits the token owner's permissions | Yes, by OAuth scope and admin role | Yes, by OAuth scope and admin role |
| MIM schema reflects granted access | No, the full schema is always shown | Yes | Yes |
| Setup effort | Lowest | Moderate | Moderate, plus certificate work |

## API token

The quickest option. An API token carries the Okta permissions of the account that created it, and that account must stay active for the token to keep working.

Because a token carries no scope information the connector can read, MIM always displays the full user and group schema. Nothing stops you selecting an attribute or operation the token's account is not allowed to perform, so the MIM configuration has to match that account's access by hand.

Choose it when you want the shortest path, or to keep the method an existing deployment already uses.

## OAuth with a private JWK

The conventional OAuth setup. The private key is a JWK in a file on the MIM server, and only its public half is registered in Okta. Okta can generate the key pair for you when you create the app, or you can bring your own.

Choose it when an access-controlled key file on the MIM server is acceptable.

## OAuth with an X.509 certificate

The same OAuth flow, but the signing key comes from a Windows certificate instead of a file. That lets a Windows cryptographic provider, TPM, or HSM hold the private key, so it need never be exportable and need never exist as a file.

Choose it when your key-handling policy rules out a private key in a file.

## Client secrets

There is no client secret option, and that is Okta's rule rather than ours. A service app that requests Okta API scopes must authenticate with `private_key_jwt`. Both OAuth options here use it.

## The OAuth service app

Both OAuth methods use an Okta API Services app. Setting one up means:

1. Registering a public key in Okta
2. Granting the OAuth scopes for what MIM will manage
3. Assigning an admin role, and a resource set if you want to narrow it further
4. Entering the client ID and the key reference in MIM

The scopes decide what MIM presents in its schema. The admin role decides what Okta actually permits at run time. They are separate controls, and both have to be right. See [Create the OAuth service app](../authentication/oauth-service-app.md).
