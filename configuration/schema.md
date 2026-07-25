# Schema and attributes

The management agent reads the default Okta user schema when MIM retrieves its schema. This includes base and custom user attributes. The group schema is fixed.

## OAuth scopes

With OAuth authentication, the granted scopes determine which object types and export operations MIM sees.

![The user and group object types available after schema retrieval.](../images/v3/mim-select-object-types.png)

| Granted scope | MIM schema |
| --- | --- |
| No user scope | The `user` object type is not shown. |
| `okta.users.read` | `user` is shown with import-only attributes. Write-only Okta attributes are not shown. |
| `okta.users.manage` | `user` is shown with its supported import and export attributes. |
| No group scope | The `group` object type is not shown. |
| `okta.groups.read` | `group` is shown with import-only attributes. |
| `okta.groups.manage` | `group` is shown with its supported import and export attributes. |

`okta.schemas.read` is required to retrieve the schema. If both read and manage are granted for an object type, the manage result applies.

The management agent asks Okta for the supported schema, user, and group scopes and uses the scopes returned in the access token to build the MIM schema. It does not infer access from the app configuration entered by the operator.

API-token authentication shows the full `user` and `group` schema.

OAuth scopes and administrative roles solve different parts of access control. Scopes determine what the management agent presents to MIM. The app's assigned administrative role and resource set determine which objects and operations Okta actually permits. Okta does not expose those effective role boundaries during schema retrieval, so a schema can be retrieved successfully while an import or export against an out-of-scope object returns `403 Forbidden`.

## User attributes

The management agent adds these attributes to the attributes returned by the Okta user schema.

| Attribute | Type | Direction |
| --- | --- | --- |
| `id` | String | Import-only anchor |
| `status` | String | Import only |
| `created` | String | Import only |
| `activated` | String | Import only |
| `statusChanged` | String | Import only |
| `lastLogin` | String | Import only |
| `lastUpdated` | String | Import only |
| `passwordChanged` | String | Import only |
| `provider.type` | String | Import only |
| `provider.name` | String | Import only |
| `enrolledFactors` | Multivalued string | Import only |
| `availableFactors` | Multivalued string | Import only |
| `suspended` | Boolean | Import and export with user management access, otherwise import only |

Use `suspended` for suspension changes. Do not create an outbound flow for `status`.

![Selecting user lifecycle attributes, including suspended.](../images/v3/mim-select-user-lifecycle-attributes.png)

## Custom user attributes

Create custom attributes in the default Okta user profile before retrieving the MIM schema. Their direction in MIM follows the mutability configured in Okta:

| Okta mutability | MIM direction |
| --- | --- |
| `READ_WRITE` | Import and export |
| `WRITE_ONLY` | Export only when user management is available |
| `READ_ONLY` or `IMMUTABLE` | Import only |

The following Okta data types are supported:

| Okta type | MIM type |
| --- | --- |
| `string` | String |
| `boolean` | Boolean |
| `integer` | Integer |
| `number` | String |
| `array` | Multivalued attribute |

`managerId` is presented as a reference to another Okta user.

![Custom Okta profile attributes on the MIM Select Attributes page.](../images/v3/mim-select-user-custom-attribute.png)

## Group attributes

MIM presents attributes from all selected object types in one combined list. The group `member` attribute can therefore appear alongside selected user and custom profile attributes.

![The combined attribute list, including the group member attribute.](../images/v3/mim-select-group-attributes.png)

| Attribute | Type | Direction |
| --- | --- | --- |
| `id` | String | Import-only anchor |
| `created` | String | Import only |
| `lastUpdated` | String | Import only |
| `lastMembershipUpdated` | String | Import only |
| `type` | String | Import only |
| `name` | String | Import and export with group management access, otherwise import only |
| `description` | String | Import and export with group management access, otherwise import only |
| `member` | Multivalued reference | Import and export with group management access, otherwise import only |

Only `OKTA_GROUP` groups can be changed. Do not create outbound flows for `BUILT_IN` or `APP_GROUP` groups.

## Import performance

Selecting `availableFactors` or `enrolledFactors` adds factor queries for every imported user. Selecting group `member` adds a membership query for every imported group. Select these attributes only when the MIM solution needs them.

## Schema refresh

Retrieve the schema again after:

* Adding, removing, or changing a custom Okta user attribute
* Changing OAuth scope grants
* Installing a release that changes the management agent schema

After retrieving the schema, review object types and attribute directions, update attribute flows, and run a Full Import and Full Synchronization before resuming exports.
