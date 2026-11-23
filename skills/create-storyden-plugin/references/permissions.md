# Storyden plugin API permissions

Declared on `manifest.access.permissions`. The host provisions a bot account
with exactly these names. Source: `github.com/Southclaws/storyden/api/common/permission.yaml`.

Request the smallest set that covers `BuildAPIClient` calls.

## Catalog

| Permission                      | Use for                                                |
| ------------------------------- | ------------------------------------------------------ |
| `CREATE_POST`                   | Create threads or replies                              |
| `READ_PUBLISHED_THREADS`        | `ThreadGet` / `ThreadList` for public discussions      |
| `CREATE_REACTION`               | Add emoji reactions                                    |
| `MANAGE_POSTS`                  | Delete, pin, move posts                                |
| `MANAGE_CATEGORIES`             | Create or edit categories                              |
| `CREATE_INVITATION`             | Create invites                                         |
| `READ_PUBLISHED_LIBRARY`        | Read published library nodes                           |
| `MANAGE_LIBRARY`                | Publish, accept, reject, edit library pages            |
| `SUBMIT_LIBRARY_NODE`           | Submit new library pages                               |
| `SUBMIT_LIBRARY_NODE_CHANGES`   | Submit edits to existing pages                         |
| `UPLOAD_ASSET`                  | Upload images and media                                |
| `MANAGE_EVENTS`                 | Create, edit, remove activities/events                 |
| `LIST_PROFILES`                 | List members                                           |
| `READ_PROFILE`                  | `ProfileGet` for any member                            |
| `CREATE_COLLECTION`             | Own collections                                        |
| `LIST_COLLECTIONS`              | List published collections                             |
| `READ_COLLECTION`               | Read any published collection                          |
| `MANAGE_COLLECTIONS`            | Manage others' collections                             |
| `COLLECTION_SUBMIT`             | Submit items to others' collections                    |
| `USE_PERSONAL_ACCESS_KEYS`      | Personal access keys / MCP                             |
| `USE_OAUTH_CLIENTS`             | OAuth/OIDC authorize as this account                   |
| `MANAGE_SETTINGS`               | Admin site settings                                    |
| `MANAGE_ACCOUNTS`               | Provision and lifecycle-manage accounts                |
| `MANAGE_WARNINGS`               | Issue and review warnings                              |
| `MANAGE_SUSPENSIONS`            | Suspend or reinstate                                   |
| `MANAGE_ROLES`                  | Roles and assignments                                  |
| `MANAGE_REPORTS`                | Triage reports                                         |
| `VIEW_ACCOUNTS`                 | Account records by ID                                  |
| `VIEW_MODERATION_NOTES`         | Read internal notes                                    |
| `MANAGE_MODERATION_NOTES`       | Write internal notes                                   |
| `USE_ROBOTS`                    | Invoke robots (`RunRobot`)                             |
| `MANAGE_ROBOTS`                 | Create and edit robots                                 |
| `ADMINISTRATOR`                 | Full admin. Do not request unless the user asks.       |

## Common sets

| Plugin job                           | Typical permissions                           |
| ------------------------------------ | --------------------------------------------- |
| Read threads for a notification      | `READ_PUBLISHED_THREADS`                      |
| Read threads plus author handles     | `READ_PUBLISHED_THREADS`, `READ_PROFILE`      |
| Post or reply as the plugin          | `CREATE_POST`, `READ_PUBLISHED_THREADS`       |
| React to posts                       | `CREATE_REACTION`, `READ_PUBLISHED_THREADS`   |
| Save links / library writes          | add library read/manage permissions as needed |
| Invoke a robot                       | `USE_ROBOTS` plus whatever the robot reads    |

Omit `access` entirely if the plugin never calls the Storyden HTTP API.
