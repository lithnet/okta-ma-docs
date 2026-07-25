# Imports and exports

## Full Import

A Full Import reads all selected users and groups. Run it before the first Delta Import and after changing object selection, group import settings, or schema configuration.

Schedule periodic full imports. Okta cannot return an object after it has been permanently deleted, so a Delta Import cannot detect that deletion.

## Delta Import

A Delta Import reads users and groups changed since the previous successful import. If no starting point is available, run a Full Import.

After an export, run a Delta Import and Delta Synchronization to confirm the changes. Use a Full Import to confirm a permanent deletion.

## Export

An Export sends pending adds, updates, and deletes to Okta.

Some operations can complete partially. For example, a user can be created before activation fails, or a group can be created before a membership update fails. Check the object in Okta and run an import before retrying a failed create.

## Rate limits

Okta rate limits apply to all management agent operations. Import duration and API usage increase when factor attributes or group membership are selected. Other applications using the same Okta organization also consume its rate limits.

Use the per-object enumeration and processing timings in the [management agent log](../administration/logging-and-monitoring.md#reading-import-diagnostics) to identify where an import is spending time. Page-size and concurrency overrides are described in [Advanced settings](../administration/advanced-settings.md).
