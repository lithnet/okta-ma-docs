---
description: What the MIM server needs before you install the management agent.
---

# System requirements

Install the management agent on the server running the MIM Synchronization Service. It needs:

* MIM 2016 Synchronization Service, version 4.1.3441 or later
* 64-bit Windows Server
* .NET Framework 4.8
* Local administrator rights to install or upgrade
* Outbound HTTPS to your Okta org

The installer finds the Synchronization Service from the registry, so there is no install path to choose, and it will not run if the service is not there. The .NET runtime the connector itself uses ships inside the MSI, so there is nothing else to install.

The MIM Synchronization Service account needs:

* Write access to the directory holding the management agent log file
* Read access to the private JWK file, if you use private JWK authentication
* Use of the certificate private key, if you use X.509 certificate authentication

If the server reaches the internet through a proxy, set that up before you retrieve the schema. See [Configure an HTTP proxy](proxy.md).
