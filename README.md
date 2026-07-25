# Okta Management Agent for Microsoft Identity Manager

The Lithnet Okta Management Agent connects Microsoft Identity Manager (MIM) Synchronization Service to Okta. It can import and manage users, groups, group membership, user lifecycle state, and passwords.

## Getting started

Start with the [getting started guide](installation/getting-started.md). It will take you through:

1. Deciding which Okta objects MIM will manage
2. Choosing an authentication method
3. Preparing the required Okta account or service app
4. Installing the management agent
5. Creating and configuring the management agent in MIM
6. Running the first import and testing exports

## Authentication options

The management agent supports:

* An Okta API token
* OAuth 2.0 using a private RSA or EC JWK file
* OAuth 2.0 using an RSA or EC certificate in a Windows certificate store

See [choosing an authentication method](installation/authentication.md) if you are unsure which option to use.

## Project resources

* [Releases](https://github.com/lithnet/okta-managementagent/releases)
* [Source code](https://github.com/lithnet/okta-managementagent)
* [Issue tracker](https://github.com/lithnet/okta-managementagent/issues)
* [Lithnet enterprise support](https://lithnet.io/products/mim?utm_source=okta-ma-docs&utm_medium=docs&utm_campaign=mim-ups)
