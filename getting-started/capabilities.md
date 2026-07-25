# Supported objects and operations

The management agent supports `user` and `group` objects. Both use the Okta object `id` as their anchor.

## Users

| Operation | Supported |
| --- | --- |
| Full import | Yes |
| Delta import | Yes |
| Create | Yes |
| Update profile | Yes, according to the Okta user schema |
| Suspend and unsuspend | Yes |
| Deactivate | Yes |
| Permanently delete | Optional |
| Set and change password | Yes |

The user schema includes the base and custom attributes in the default Okta user profile.

## Groups

| Operation | Supported |
| --- | --- |
| Full import | Yes |
| Delta import | Yes |
| Create | Yes, for `OKTA_GROUP` groups |
| Update name and description | Yes, for `OKTA_GROUP` groups |
| Add and remove members | Yes, for `OKTA_GROUP` groups |
| Delete | Yes, for `OKTA_GROUP` groups |

The management agent can also import `BUILT_IN` and `APP_GROUP` groups. These groups are read-only because they are managed by Okta or another application.

## OAuth permissions

The scopes granted to an OAuth service app determine which object types and operations appear in MIM. A read scope presents an import-only object type. A manage scope presents the supported import and export operations. See [OAuth service app configuration](../authentication/oauth-service-app.md).

API-token authentication presents both object types with their supported import and export operations. The account that created the token must have sufficient access in Okta.

## Limitations

* A delta import cannot detect an object that has been permanently deleted from Okta. Schedule periodic full imports.
* Selecting group membership adds a membership query for each imported group.
* Selecting `availableFactors` or `enrolledFactors` adds factor queries for each imported user.
* Okta API rate limits apply to imports and exports.
* Join rules, projections, connector filters, and attribute flows must be configured for the MIM deployment.
