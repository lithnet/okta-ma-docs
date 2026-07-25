# Advanced settings

Advanced settings are stored in:

```text
C:\Program Files\Lithnet\Okta Management Agent\appsettings.json
```

Stop active run profiles before editing the file. Restart the MIM Synchronization Service after saving a change.

Keep the `OktaMA` JSON object and change only the setting that needs tuning. A setting that is not already present in the installed file can be added to that object. For example:

```json
{
  "OktaMA": {
    "UserListPageSize": 200,
    "UserImportConcurrency": 8,
    "GroupListPageSize": -1,
    "GroupImportConcurrency": 8
  }
}
```

HTTP proxy settings are provided through the standard .NET environment variables, not this file. See [Configure an HTTP proxy](../installation/proxy.md).

## UserListPageSize

Sets the number of users requested on each page. The default is `200`.

Use a positive value no greater than `200`. Smaller values increase the number of API requests. Use the default unless a different value is required for the Okta organization.

## GroupListPageSize

Sets the number of groups requested on each page. The default is `-1`, which uses the Okta default.

Use a positive value to specify a page size. Okta recommends a value no greater than `200`. Smaller values increase the number of API requests.

## UserImportConcurrency

Sets the maximum number of users processed concurrently after they are returned by Okta. This includes any additional factor requests required by the selected schema.

When the setting is omitted, the default is twice the number of logical processors, capped at `8`. A value less than `1` is treated as `1`.

Increase this value only after reviewing import duration and Okta rate-limit behaviour. Higher values can reduce processing time when factor attributes are selected, but also allow more requests to run concurrently.

## GroupImportConcurrency

Sets the maximum number of groups processed concurrently after they are returned by Okta. This includes the additional membership request made when the `member` attribute is selected.

When the setting is omitted, the default is twice the number of logical processors, capped at `8`. A value less than `1` is treated as `1`.

Increase this value only after reviewing import duration and Okta rate-limit behaviour.
