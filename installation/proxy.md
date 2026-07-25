# Configure an HTTP proxy

The management agent uses the standard .NET proxy configuration for OAuth token requests and Okta API requests.

Complete this guide only when the MIM server requires an HTTP proxy to reach the Okta organization.

## Step 1: Choose the environment variables

Use `HTTPS_PROXY` to specify the proxy used for HTTPS requests:

```text
http://proxy.example.com:8080
```

Use `NO_PROXY` when selected hosts must bypass the proxy. Separate entries with commas:

```text
localhost,127.0.0.1,.example.com
```

`HTTP_PROXY` configures HTTP requests. `ALL_PROXY` provides a fallback when a protocol-specific variable is not set.

The management agent communicates with Okta over HTTPS, so `HTTPS_PROXY` is the usual setting.

## Step 2: Configure the MIM server

Open PowerShell as an administrator and create machine environment variables:

```powershell
[Environment]::SetEnvironmentVariable(
    'HTTPS_PROXY',
    'http://proxy.example.com:8080',
    'Machine')

[Environment]::SetEnvironmentVariable(
    'NO_PROXY',
    'localhost,127.0.0.1',
    'Machine')
```

Omit `NO_PROXY` when no bypass entries are required.

Machine environment variables are used so the MIM Synchronization Service receives the settings regardless of which account runs the service.

## Step 3: Restart the MIM Synchronization Service

Restart the MIM Synchronization Service after adding, changing, or removing a proxy environment variable. A running service does not receive later changes to the machine environment.

## Step 4: Test the connection

1. Open Synchronization Service Manager.
2. Open the Okta management agent properties.
3. Retrieve the schema.
4. If the schema is retrieved, run a controlled import.

If the connection fails, check the proxy address, firewall rules, proxy access for the MIM Synchronization Service account, and the management agent log.

## Remove the proxy configuration

Open PowerShell as an administrator and remove the machine environment variables:

```powershell
[Environment]::SetEnvironmentVariable('HTTPS_PROXY', $null, 'Machine')
[Environment]::SetEnvironmentVariable('NO_PROXY', $null, 'Machine')
```

Restart the MIM Synchronization Service after removing the variables.

When no proxy environment variable is configured, .NET uses the proxy settings of the MIM Synchronization Service account. If that account has no proxy configured, requests are sent directly.

See Microsoft's [HttpClient default proxy documentation](https://learn.microsoft.com/en-us/dotnet/api/system.net.http.httpclient.defaultproxy) for the complete environment-variable behavior.
