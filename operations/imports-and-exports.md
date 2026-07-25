---
description: What each run operation does against Okta, and where the edges are.
---

# Imports and exports

## Full Import

Keep one in the schedule. It is the only operation that will notice an object permanently deleted from Okta, because a delta import can only report on objects Okta can still return.

Run one after changing the group import settings on the Global Parameters page, since those change which groups Okta is asked for.

## Delta Import

The watermark is the Okta `lastUpdated` value. Groups carry `lastMembershipUpdated` as well, so a membership change is picked up even when the group profile itself has not changed.

A permanent delete is the one thing a delta import cannot confirm. Use a full import for those.

## Export

Exports are not transactional, and this is the thing to design around. A single object's export can be several API calls, and any one of them can fail after the earlier ones have succeeded:

* A user can be created and its activation fail.
* A user can be created and a suspension fail.
* A group can be created and a membership assignment fail.

So when a create reports an error, look at Okta before retrying. The object is quite possibly there. Import and reconcile it rather than exporting the create a second time, which Okta will reject as a duplicate.

## Rate limits

Every import and export consumes the Okta org's rate limit, and so does everything else using that org. The management agent has no way to reserve capacity.

Import cost is driven mostly by object count and by the per-object attributes: `enrolledFactors` and `availableFactors` each cost one call per user, and group `member` costs one call per group.

The management agent log records the enumeration and per-object processing time separately, which is how you tell a slow Okta listing from slow per-object processing. See [reading import diagnostics](../administration/logging-and-monitoring.md#reading-import-diagnostics). Page size and concurrency can be tuned from [Advanced settings](../administration/advanced-settings.md), but read the timings first.
