# Logging and monitoring

Use the MIM run history, management agent log, and Windows Application event log when investigating an operation.

## Management agent log

The log path, level, and retention period are configured on the Connectivity page.

Available log levels are:

* `Trace`
* `Debug`
* `Info`
* `Warn`
* `Error`
* `Fatal`

Use `Info` for normal operation. Use `Debug` or `Trace` while reproducing a problem, then return to `Info`.

The MIM Synchronization Service account must be able to create and append to the log file.

Log timestamps use the MIM server's local time.

## Reading import diagnostics

At `Info` level, an import records the number of users and groups returned by Okta, the time spent enumerating each object type, the processing concurrency, and the time spent on additional factor or membership requests. These entries make it possible to distinguish a slow Okta listing request from slow per-object processing.

The final MIM import count is the combined number of connector-space entries produced for all selected object types. For example, an import containing 52 users and 52 groups reports 104 imported objects. Use the separate user and group enumeration entries in the management agent log when reconciling that total.

If `availableFactors`, `enrolledFactors`, or group `member` is selected, the log also records the additional request count, returned-value count, failures, and elapsed time. Use these figures before changing page sizes or import concurrency.

## Windows event log

Warnings and errors are written to the Windows **Application** log with the source:

```text
Lithnet Okta MA
```

## MIM run history

Use MIM run history to review the run result, object counts, discovery errors, and export errors. Open the individual error details and match the run time with the management agent log.

## Monitoring

Monitor:

* Failed run profiles
* Unexpected zero-object imports
* Import and export error counts
* Changes in run duration
* Okta rate-limit errors
* Log file growth and write failures
* API-token validity or OAuth app changes
* Certificate expiry when X.509 authentication is used
* Completion of scheduled full imports

## Support information

Collect the following when raising a support request:

* Product and MIM versions
* Management agent and run profile names
* Run start time and time zone
* MIM run-history details
* The matching management agent log entries
* Windows Application events from `Lithnet Okta MA`
* Authentication method
* Certificate provider and store location when applicable

Remove API tokens, OAuth access tokens, private keys, passwords, and unrelated user data before sharing logs or screenshots.
