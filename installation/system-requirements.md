# System requirements

The management agent requires:

* Microsoft Identity Manager 2016 Synchronization Service version 4.1.3441 or later
* A supported 64-bit Windows Server operating system
* .NET Framework 4.8
* Local administrator rights to install or upgrade the management agent
* Outbound HTTPS access to the Okta organization

The installer includes the runtime required by the management agent. A separate .NET 10 runtime installation is not required.

The MIM Synchronization Service account requires:

* Write access to the configured log directory
* Read access to the private JWK file when private JWK authentication is used
* Access to the certificate private key when certificate authentication is used

For OAuth authentication, prepare an Okta API Services app with the required public key, OAuth scopes, and administrative role. For API-token authentication, prepare an API token created by an account with the required Okta access. The setup guides walk through both options.

If outbound HTTPS access requires a proxy, complete [Configure an HTTP proxy](proxy.md) before retrieving the management agent schema.
