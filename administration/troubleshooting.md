# Troubleshooting

Start with the MIM run-history error. Match its time with the management agent log and the Windows Application event log source `Lithnet Okta MA`.

## Installation and configuration

| Problem | Check |
| --- | --- |
| **Okta (Lithnet)** is not listed | Close and reopen Synchronization Service Manager. Restart the MIM Synchronization Service after an install or upgrade. |
| Connectivity page cannot be saved | Complete all fields required by the selected authentication method. Check the tenant URL, timeout, and log path. |
| Connection works interactively but fails in MIM | Check the `HTTPS_PROXY` and `NO_PROXY` environment inherited by the MIM Synchronization Service. Restart the service after changing machine environment variables. |
| MIM requests the API token again | Enter the current token. MIM requires encrypted values again whenever the page is changed. |
| Log file is not created | Check the path and grant the MIM Synchronization Service account write access to the directory. |

## API token

| Problem | Check |
| --- | --- |
| `401 Unauthorized` | Token value, token expiry or revocation, token owner status, network-zone restrictions, and tenant URL. |
| `403 Forbidden` | Administrative access of the account that created the token and access to the target object. |

## OAuth

| Problem | Check |
| --- | --- |
| `invalid_client` | Client ID, tenant URL, registered public key, `kid`, signing algorithm, and certificate validity. |
| `invalid_scope` or `consent_required` | Grant `okta.schemas.read` and at least one supported user or group scope to the service app. |
| Token succeeds but an API returns `403` | Check both the OAuth scope and the service app's administrative role and resource set. |
| Schema retrieval succeeds but export fails | Test the role permissions for the specific user, lifecycle, password, group, membership, or delete operation. |
| Schema still shows old access after scope changes | Retrieve the management agent schema again. MIM schemas do not change automatically. |

## Private JWK

| Problem | Check |
| --- | --- |
| Path must be fully qualified | Enter a drive-qualified or UNC path. The field stores a path, not the JWK contents. |
| File not found or access denied | Check the path and grant the MIM Synchronization Service account read access. |
| Invalid JWK JSON | Use one private JWK object, not a JWKS collection. Check the `kid`, `alg`, key type, private values, UTF-8 encoding, and 65,536-byte limit. |
| Key has no private values | Confirm that the private JWK file was selected, not the public JWK registered in Okta. |

## X.509 certificate

| Problem | Check |
| --- | --- |
| Certificate not found | Check the service account's `CurrentUser\My` store, then `LocalMachine\My`. The interactive administrator has a different CurrentUser store. |
| Thumbprint is rejected | Enter the 40-character hexadecimal certificate thumbprint. Spaces are permitted. |
| Private key cannot be used | Grant the MIM Synchronization Service account access to the private key. Check HSM, TPM, smart-card, or provider-specific access requirements. |
| Certificate is not valid | Check `NotBefore`, `NotAfter`, and the MIM server time. |
| Certificate key is not supported | Use RSA with at least 2048 bits, or EC P-256, P-384, or P-521. |

## Schema and imports

| Problem | Check |
| --- | --- |
| Custom user attribute is missing | Add it to the default Okta user profile, then retrieve the MIM schema again. |
| `user` or `group` is missing | Grant the matching OAuth read or manage scope, then retrieve the MIM schema again. |
| Attributes are import-only | Grant the matching OAuth manage scope, then retrieve the MIM schema again. |
| Delta Import reports no starting point | Run a Full Import for that object type. |
| Import is slow | Compare enumeration and processing timings in the management agent log. Check selected factor attributes, group `member`, import concurrency, object count, group size, page-size settings, and Okta rate limits. |
| MIM imported-object count is higher than the user count | The MIM count includes every selected object type. Compare the separate user and group counts in the management agent log. |
| Expected groups are missing | Check the selected object types and the **Include built-in groups** and **Include app groups** settings. |
| Import returns no objects | Check object-type selection, tenant contents, OAuth scopes, Okta role resource sets, and group import settings. |

## Exports

| Problem | Check |
| --- | --- |
| Create failed but the object exists in Okta | Import and reconcile the object before retrying. A later activation or membership action may have failed after creation. |
| Built-in or app group update fails | Remove outbound flows and deletion scoping for `BUILT_IN` and `APP_GROUP` groups. |
| Suspension fails | Check the current Okta user status. Export `suspended`, not `status`. |
| Permanent deletion is not confirmed | Run a Full Import. |
| Membership change returns `403` | Check the group and user resource sets and the group membership role permissions. |

## Passwords

| Problem | Check |
| --- | --- |
| Password management is not invoked | MIM password synchronization, PCNS or source configuration, connector joins, and target management agent selection. |
| Password is rejected | Okta password policy, user status, authentication provider, user permissions, and `okta.users.manage`. |
| Password change is rejected | The current password and all password-set requirements. |
