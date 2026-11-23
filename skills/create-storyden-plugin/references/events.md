# Storyden plugin events

Source of truth in code: `github.com/Southclaws/storyden/lib/plugin/rpc`
(`Event*` types, `event_definitions_gen.go`) and generated SDK methods in
`sdk/go/storyden/handlers.go`.

Subscribe with the **event type name** in `manifest.yaml` `events_consumed`.
Register the matching `On*` method.

Payloads are mostly IDs. Load display data with `BuildAPIClient`.

## Discussion

| Event                            | SDK method                   | Payload                                        | When it fires                                                                                        |
| -------------------------------- | ---------------------------- | ---------------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `EventThreadPublished`           | `OnThreadPublished`          | `id`                                           | Thread is visible as published (create or visibility change).                                        |
| `EventThreadUnpublished`         | `OnThreadUnpublished`        | `id`                                           | Previously published thread left published visibility.                                               |
| `EventThreadUpdated`             | `OnThreadUpdated`            | `id`                                           | Thread update succeeded.                                                                             |
| `EventThreadDeleted`             | `OnThreadDeleted`            | `id`                                           | Thread deleted.                                                                                      |
| `EventThreadReplyCreated`        | `OnThreadReplyCreated`       | `thread_id`, `reply_id`, author IDs            | New reply created and **stayed published** (not moved to review).                                    |
| `EventThreadReplyPublished`      | `OnThreadReplyPublished`     | `thread_id`, `reply_id`                        | Reply visibility transitioned to published (for example after review).                               |
| `EventThreadReplyUnpublished`    | `OnThreadReplyUnpublished`   | `thread_id`, `reply_id`                        | Published reply left published visibility.                                                           |
| `EventThreadReplyUpdated`        | `OnThreadReplyUpdated`       | `thread_id`, `reply_id`                        | Reply update succeeded.                                                                              |
| `EventThreadReplyDeleted`        | `OnThreadReplyDeleted`       | `thread_id`, `reply_id`                        | Reply deleted.                                                                                       |

Happy-path new reply: `EventThreadReplyCreated` only. Do not also expect
`EventThreadReplyPublished` on create.

## Engagement

| Event                   | SDK method            | Payload                           | When                            |
| ----------------------- | --------------------- | --------------------------------- | ------------------------------- |
| `EventPostLiked`        | `OnPostLiked`         | `post_id`, `root_post_id`         | Like added                      |
| `EventPostUnliked`      | `OnPostUnliked`       | `post_id`, `root_post_id`         | Like removed                    |
| `EventPostReacted`      | `OnPostReacted`       | `post_id`, `root_post_id`         | Emoji reaction added            |
| `EventPostUnreacted`    | `OnPostUnreacted`     | `post_id`, `root_post_id`         | Emoji reaction removed          |
| `EventMemberMentioned`  | `OnMemberMentioned`   | `by`, `source`, `item`            | Mention detected (not self)     |

## Categories

| Event                      | SDK method               | Payload          | When                                        |
| -------------------------- | ------------------------ | ---------------- | ------------------------------------------- |
| `EventCategoryUpdated`     | `OnCategoryUpdated`      | `id`, `slug`     | Category created, updated, or moved         |
| `EventCategoryDeleted`     | `OnCategoryDeleted`      | `id`, `slug`     | Category deleted                            |

## Library nodes

| Event                              | SDK method                         | Payload                                                | When                                                |
| ---------------------------------- | ---------------------------------- | ------------------------------------------------------ | --------------------------------------------------- |
| `EventNodeCreated`                 | `OnNodeCreated`                    | `id`, `slug`                                           | Node created                                        |
| `EventNodeUpdated`                 | `OnNodeUpdated`                    | `id`, `slug`                                           | Node updated, moved, or schema-affected             |
| `EventNodeDeleted`                 | `OnNodeDeleted`                    | `id`, `slug`                                           | Node deleted                                        |
| `EventNodePublished`               | `OnNodePublished`                  | `id`, `slug`                                           | Node became published                               |
| `EventNodeUnpublished`             | `OnNodeUnpublished`                | `id`, `slug`                                           | Node left published                                 |
| `EventNodeSubmittedForReview`      | `OnNodeSubmittedForReview`         | `id`, `slug`                                           | Node entered review                                 |
| `EventNodeVersionDraftCreated`     | `OnNodeVersionDraftCreated`        | `node_id`, `node_slug`, `version_id`, `author_id`      | Draft version created                               |
| `EventNodeVersionDraftUpdated`     | `OnNodeVersionDraftUpdated`        | same                                                   | Draft version updated                               |
| `EventNodeVersionDraftDeleted`     | `OnNodeVersionDraftDeleted`        | same                                                   | Draft discarded                                     |
| `EventNodeVersionDraftApplied`     | `OnNodeVersionDraftApplied`        | same                                                   | Draft applied                                       |

## Accounts and moderation

| Event                           | SDK method                      | Payload                                        | When                                  |
| ------------------------------- | ------------------------------- | ---------------------------------------------- | ------------------------------------- |
| `EventAccountCreated`           | `OnAccountCreated`              | `id`                                           | Account created                       |
| `EventAccountUpdated`           | `OnAccountUpdated`              | `id`                                           | Profile, email, or roles changed      |
| `EventAccountSuspended`         | `OnAccountSuspended`            | `id`                                           | Account suspended                     |
| `EventAccountUnsuspended`       | `OnAccountUnsuspended`          | `id`                                           | Account reinstated                    |
| `EventModerationNoteCreated`    | `OnModerationNoteCreated`       | `account_id`, `note_id`                        | Internal note created                 |
| `EventModerationNoteDeleted`    | `OnModerationNoteDeleted`       | `account_id`, `note_id`                        | Internal note deleted                 |
| `EventAccountWarned`            | `OnAccountWarned`               | `account_id`, `author_id`, `warning_id`        | Warning issued                        |
| `EventAccountWarningUpdated`    | `OnAccountWarningUpdated`       | ids plus `previous_reason`, `reason`           | Warning edited                        |
| `EventAccountWarningDeleted`    | `OnAccountWarningDeleted`       | `account_id`, `author_id`, `warning_id`        | Warning deleted                       |
| `EventReportCreated`            | `OnReportCreated`               | `id`, optional `reported_by`, `target`         | Report created                        |
| `EventReportUpdated`            | `OnReportUpdated`               | `id`, `status`, optional handler/target        | Report updated                        |

## Activities and settings

| Event                       | SDK method                | Payload       | When                                           |
| --------------------------- | ------------------------- | ------------- | ---------------------------------------------- |
| `EventActivityCreated`      | `OnActivityCreated`       | `id`          | Activity/event created                         |
| `EventActivityUpdated`      | `OnActivityUpdated`       | `id`          | Activity updated                               |
| `EventActivityDeleted`      | `OnActivityDeleted`       | `id`          | Activity deleted                               |
| `EventActivityPublished`    | `OnActivityPublished`     | `id`          | Activity became published                      |
| `EventSettingsUpdated`      | `OnSettingsUpdated`       | `settings`    | Admin settings saved                           |

If `handlers.go` in the pinned Storyden version has a new `On*` method, prefer
that over this table.
