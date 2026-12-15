# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.12.13] - 2026-12-15

### Added
- **insightfinder_project**: New `incident_resolution_setting` (Attributes, Optional, Computed) attribute with `enabled`, `core_id_path`, `core_status_path`, `active_status`, `resolved_status` and `lookback_window_mins` (all required when the block is set). Maps to `incidentResolutionSetting` in the project settings, which was not read or sent before. When omitted, the current server value is kept.

### Fixed
- **insightfinder_project**: `terraform import` now works. The import only set `id`, so the follow-up read looked the project up with an empty `project_name` and failed with HTTP 400.

## [1.12.12] - 2026-12-14

### Added
- **insightfinder_system_settings**: New `component_level_dampening_components` and `component_level_incident_consolidation_components` (List of String, Optional, Computed) attributes on `notifications_settings`. They limit component-level dampening and component-level incident consolidation to the listed components (an empty list means every component). Map to `componentLevelDampeningComponents` and `componentLevelIncidentConsolidationComponents` in the health view setting, which were not read or sent before.
- **insightfinder_system_settings**: New `enable_consolidation_for_dampened_incident` (Bool, Optional, Computed) attribute on `notifications_settings`. When `false`, dampened incidents can no longer act as consolidation primaries. Maps to `enableConsolidationForDampenedIncident`. Left out of config, the server value is kept (the backend default is `true`).
- **insightfinder_system_settings**: New `email_config_per_project` (Map of Attributes, Optional, Computed) attribute on `notifications_settings`, keyed by project name, with `send_metric_description_for_log_to_metric_incident` (Bool, default `false`). Maps to `emailConfigPerProjectMap`, which was not read or sent before.
- **insightfinder_system_settings**: New `priority` (Bool, Optional, Computed, default `false`) attribute on `notifications_settings.custom_consolidation_rules`. When `true`, the rule runs before all other consolidation algorithms. Maps to the per-rule `pri` field, which was not read or sent before.

### Fixed
- **insightfinder_system_settings**: Applying `notifications_settings` no longer resets the fields above on other systems. The health view API is updated by sending back the settings for every system of the account, and these fields were missing from the client struct, so any apply cleared them on all systems, not just the managed one.

## [1.12.11] - 2026-12-12

### Changed
- Re-release of 1.12.10 with no code changes. 1.12.10 was published on GitHub but was not picked up by the Terraform Registry, so `terraform init` could not find it. Use 1.12.11 to get `enable_ticket_state_sync` on `insightfinder_servicenow`.

## [1.12.10] - 2026-12-11

### Added
- **insightfinder_servicenow**: New `enable_ticket_state_sync` (Bool, Optional, Computed, default `false`) attribute on `project_configs`. Maps to the per-project `enableTicketStateSync` ServiceNow integration setting, which syncs the ServiceNow ticket state back to InsightFinder. Previously this field was not read or sent, so any apply dropped it for every project in `project_configs`.

## [1.12.9] - 2026-12-01

### Added
- **insightfinder_servicenow**: New `service_now_llm_recommendation_field` (String, Optional, Computed) attribute. Maps to the `serviceNowLLMRecommendationField` ServiceNow integration setting, the ticket field the LLM resolution recommendation is written to (e.g. `u_probable_cause`). Read back from the root-level value with a fallback to `configs`. When left out of config the planned value is taken from state and sent back unchanged, so existing configurations plan no changes and the server value is kept.

## [1.12.8] - 2026-11-23

### Added
- **insightfinder_project**: New `default_instance_name` (String, Optional, Computed) and `data_quality_anomaly_metric` (Bool, Optional, Computed) attributes on `l2m_settings.json_parsers`. Map to the `defaultInstanceName` and `dataQualityAnomalyMetric` log-to-metric JSON parser fields that the AI WatchTower data quality monitor sets (`"All"` for entries without the instance name key, and `true` on its anomalous data value series). Previously these fields could not be sent, so applying `l2m_settings` to a data quality log project dropped them and broke the anomalous data value check. Left out of config, both keep the value already on the server, so existing configurations plan no changes.
- **insightfinder_project**: New `log_to_metric_instance_aggregation` (Bool, Optional, Computed) and `automatic_historical_log_processing` (Bool, Optional, Computed) attributes. Map to the `logToMetricInstanceAggregation` and `automaticHistoricalLogProcessing` log project settings. Both are only sent when set in config, so leaving them out never changes the backend value. `automatic_historical_log_processing` requires a backend build that includes II-25564 (currently `staging`).

## [1.12.7] - 2026-11-10

### Added
- **insightfinder_system_settings**: New `feedback_learning_setting` block (Attributes, Optional) with `enabled` (Bool, Optional, Computed), `instance_level` (Bool, Optional, Computed), `min_vote_count` (Int64, Optional, Computed), `confidence_threshold` (Int64, Optional, Computed) and `block_expiry_days` (Int64, Optional, Computed). Maps to the `GET`/`POST /api/external/v1/feedback-learning-setting` system API. The API overwrites every field on each write, so fields left unset in config are read from the server first and sent back unchanged.

### Fixed
- **insightfinder_system_settings**: Fixed "Provider produced inconsistent result after apply" on `notifications_settings.notification_delay_config` and `dependency_consolidation_setting` (planned `"{}"`, read back `{"e":false,"d":0,"p":{}}` / `{"sn":false,"lw":0}`) on the first update after create or import of a system that had never set them. When left out of config, these fields were planned from state and sent back as `"{}"`, which the backend fills with its defaults. Update now sends `local_kb_sensitivities`, `notification_delay_config` and `dependency_consolidation_setting` only when they are set in config, and `SetHealthViewSetting` keeps the server's current value for any of them that is not sent.
- **insightfinder_project**: `l2m_settings` entries no longer show as removed and re-added in a plan when nothing in them changed. Because `l2m_settings` is a set, nested attributes left unset in config became unknown whenever any other attribute of the project changed, so the planned entry no longer matched the one in state. A plan modifier now matches entries by `metric_project_name` and keeps the prior state value for unset nested attributes, and Update sends and stores that planned value so preserved values are not cleared on the server. When `l2m_settings` is not in config, the existing value is kept instead of being reset to null.

## [1.12.6] - 2026-11-06

### Added
- **insightfinder_servicenow**: New `enable_resolution_notes_learning` (Bool, Optional, Computed, default `false`), `resolution_notes_skip_regex` (String, Optional) and `resolution_notes_pattern_strip_regex` (String, Optional) attributes. Map to the `enableResolutionNotesLearning`, `resolutionNotesSkipRegex` and `resolutionNotesPatternStripRegex` ServiceNow integration settings added in II-25445. The learning flag is sent on every apply, since the backend rebuilds the integration from each request. The regexes are sent only when set and read back from the stored config, so an omitted regex keeps the backend default without a diff. An invalid Java regex is rejected by the backend at apply time.

## [1.12.5] - 2026-11-05

### Added
- **insightfinder_metric_project**: New `log_to_metric_rolling_window_enabled` (Bool, Optional, Computed) and `log_to_metric_rolling_window_minutes` (Int64, Optional, Computed) attributes. Map to the `logToMetricRollingWindowEnabled` and `logToMetricRollingWindowMinutes` metric project settings added in II-25288 (UI: II-25359). Only sent when set in config. The minutes value is validated to 1–600 at plan time; the backend additionally requires a whole multiple of the sampling interval longer than it (equal to it stores the default) and rejects enabling the window when a log-to-metric mapping averages or takes a median. When the minutes are omitted the backend reads back the window in force, the sampling interval in minutes.

## [1.12.4] - 2026-11-04

### Added
- **insightfinder_metric_project**: New `enable_empty_data_baseline_learning` attribute (Bool, Optional, Computed) in the "Detection tuning" section, alongside `filter_by_anomaly_in_baseline_generation`. Maps to the `enableEmptyDataBaselineLearning` metric project setting added in II-25470 (UI: II-25453, "Enable empty data baseline learning"). When `true`, a day without data is learned as zeros, so the baseline of an instance or component with no data keeps aging instead of being carried over unchanged. Defaults to `false` on the backend and is only sent when set in config.

## [1.12.3] - 2026-09-30

### Added
- **insightfinder_metric_project**: New `auto_escalate` attribute (Bool, Optional, default `false`) in each `metric_configurations` entry. When `true`, the project's `Global_<projectKey>` id is resolved after creation and used for an empty `escalate_incident_components` (omitted, `[]` or `[""]`) and for `metric_alert_settings` rows with `component_name = ""`. State keeps the values as written, and drift checks compare against the resolved id. The id comes from one cached `systemframework` call per run (refetched once for newly created projects). Metrics without `auto_escalate` are unchanged.

## [1.12.2] - 2026-09-24

### Added
- **insightfinder_system_settings**: New `dependency_consolidation_setting` attribute (String/JSON, Optional, Computed) in `notifications_settings` — configures dependency-based incident consolidation. Fields: `sn` (enabled bool), `lw` (lookback window in milliseconds). Maps to `dependencyConsolidationSetting` on the `healthviewsetting` API, which was previously absent from the `HealthViewSetting` Go struct and the resource despite being accepted and returned by that API. Because `SetHealthViewSetting` fetches all systems' settings, mutates the target, and posts the full set back, the missing field meant any value configured outside Terraform was silently wiped out for that system on every apply. Modeled as raw JSON (like `notification_delay_config`) since the field uses opaque short API keys.

## [1.12.1] - 2026-09-23

### Added
- **insightfinder_project**: New `slack_block_template` attribute (String, Optional) alongside `json_key_settings` — Slack block template string used for Slack notifications on JSON log keys. Maps to `slackNotificationAdditionalSetting.slackBlockTemplate` on the `logsummarysettings` API, which was previously absent from the resource and the Go client despite being accepted and returned by that API. Because `UpdateJsonKeySummarySettings` POSTs the full settings object on every apply, the missing field meant any Slack template configured outside Terraform was silently wiped out whenever `json_key_settings` was updated through this resource.
- **insightfinder_metric_project**: New `short_term_weight` attribute (Number, Optional, Computed) in the "Detection tuning" section — weight given to short-term data in baseline anomaly detection. Maps to `shortTermWeight`, which was the one detection-tuning field missing from `MetricProjectSettings` and the resource despite sitting alongside `high_ratio_c_value`, `dynamic_baseline_detection_flag`, `anomaly_gap_tolerance_count`, and `anomaly_dampening`, which were already supported.
- **insightfinder_log_labels**: New `rareEventEscalationExclusion` alias in `MapLabelTypeToAPIField`, mapping to the `rareEventEscalationExclusionLabels` API field returned by `projectkeywords`/`watch-tower-setting`, alongside the existing `patternName`, `incidentlist`, and `trainingWhitelist` aliases. Previously this label type could only be targeted by passing the raw API field name as `label_type` directly.

### Fixed
- **insightfinder_project**: Fixed `log_label_settings` entries with `label_type = "rareEventEscalationExclusion"` showing a perpetual diff (re-added on every `apply` even though already applied). `convertLogLabelsToState` keeps its own independently-duplicated copy of the API-field-to-label-type mapping (separate from `client.MapLabelTypeToAPIField`, which is only used by the standalone `insightfinder_log_labels` resource), and that copy — along with its two `defaultOrder`/`labelTypeOrder` fallback lists — was missing the `rareEventEscalationExclusionLabels` → `rareEventEscalationExclusion` entry. On `Read`, the API's `rareEventEscalationExclusionLabels` key was silently dropped instead of being matched back to state, so Terraform always planned to add it again.

## [1.12.0] - 2026-09-17

### Added
- **insightfinder_jira**: New resource for managing Jira external service integrations, alongside the existing Slack and ServiceNow resources. A minimal configuration needs only `account` (the Jira account email), `api_token`, `service_host`, `system_names`, `jira_project_key` and `jira_reporter_id`; `options`, `content_option`, `jira_assignee_id`, `jira_issue_fields`, `jira_close_status_id`, `description_template`, `template_field_mapping` and `field_update_rules` are optional. Supports import via `account@service_host`. No backend change was required — `ExtServiceIntegrationServlet` already exposes the full Jira API.
  - `service_host` is sent with a trailing slash, because `JiraHelper.getJiraBaseURL` appends `rest/api/` to it by plain string concatenation; without the slash the resulting host is malformed and every Jira call fails as if the credentials were wrong.
  - `Read` normalizes the host on both sides before matching, since the backend stores the value *after* appending `rest/api/`. Without this the lookup never matches and refresh reports the integration as deleted on every run.
  - `storedHost` and the delete `service_id` use that same derived form, matching what the UI sends, so the backend's key-change detection does not misfire on a plain in-place edit and delete addresses the row that actually exists.

## [1.11.3] - 2026-09-03

### Added
- **insightfinder_project**: New `custom_setting` attribute (String/JSON, Optional, Computed) — arbitrary customer-specific settings (e.g. `{"nbc":{"global_commerce":{"flow":"enabled"}}}`). Maps to `customSetting`, which was previously absent from the resource despite being accepted and returned by the `watch-tower-setting` API. Modeled as raw JSON (like `email_setting`/`base_value_setting`) since its shape and keys are customer-defined and vary arbitrarily.

## [1.11.2] - 2026-09-02

### Fixed
- **insightfinder_metric_project**: Fixed `metric_configurations` alert settings always failing with `failed to set metric settings: HTTP 404 - {"success":false,"message":"Project not found"}` on `apply`. `SetMetricSettings` sent `projectName`/`patternIdGenerationRule`/`customerName`/`data` as `multipart/form-data` fields to `componentmetricupdate`, but that endpoint's multipart parser doesn't read `projectName` correctly and 404s regardless of whether the project exists (confirmed via direct API calls against a live host, including on long-established projects). The request now sends `projectName`/`patternIdGenerationRule`/`customerName` as URL query parameters and the metric settings array as a raw `application/json` body instead; the one-by-one fallback (`setMetricSettingsOneByOne`) was updated the same way. The now-unused `DoMultipartFormRequest` client helper was removed.

## [1.11.1] - 2026-08-28

### Fixed
- **insightfinder_servicenow**: Fixed `Extra Object Attribute Value` error on every `plan`/`refresh` once `project_configs` entries were read back from the API. `projectConfigsToTF` built each entry's `enable_metric_value_update` value but omitted it from the object's own `attrTypes` map, so the resulting Object value carried an attribute not declared in its own type — surfaced by Terraform as a provider error. `attrTypes` now includes `enable_metric_value_update`.

## [1.11.0] - 2026-08-27

### Added
- **insightfinder_servicenow**: New `enable_incident_field_sync` attribute (Boolean, Optional, Computed, default `false`) inside each `project_configs` entry — enables syncing incident field updates for that project. Maps to `enableIncidentFieldSync`, which was previously absent from the `ServiceNowProjectConfig` client struct and unsupported by the resource despite being accepted and returned by the `service-integration` API.
- **insightfinder_servicenow**: New `enable_metric_value_update` attribute (Boolean, Optional, Computed, default `false`) inside each `project_configs` entry — enables syncing metric value updates for that project. Maps to `enableMetricValueUpdate`, which was previously absent from the `ServiceNowProjectConfig` client struct and unsupported by the resource despite being accepted and returned by the `service-integration` API.
- **insightfinder_system_settings**: Four new fields in `notifications_settings` to match previously-missing API fields in the `healthviewsetting` API:
  - `local_kb_sensitivities` (String/JSON, Optional, Computed) — per-project knowledge base sensitivity overrides. Maps to `localKbSensitivities`. Modeled as raw JSON (rather than a typed nested block) because the API types its `s`/`m` sub-fields inconsistently between reads and writes.
  - `anomaly_score_notification_min_delta` (Number, Optional, Computed) — minimum delta threshold for anomaly score notifications. Maps to `anomalyScoreNotificationMinDelta`.
  - `anomaly_score_notification_sensitivity` (String, Read-Only) — anomaly score notification sensitivity, derived server-side from `local_kb_sensitivities`. Maps to `anomalyScoreNotificationSensitivity`.
  - `notification_delay_config` (String/JSON, Optional, Computed) — per-project notification delay overrides. Maps to `notificationDelayConfig`.

## [1.10.10] - 2026-08-25

### Fixed
- **insightfinder_metric_project**: Fixed `metric_configurations` alert settings silently failing to apply. `SetMetricSettings` treated a persistent HTTP 204 from the batch `componentmetricupdate` request as success and returned without ever writing the settings; it now falls back to sending each entry individually (as it already did for 502), and that one-by-one fallback no longer skips entries that come back 204 — a real failure is now surfaced as an error instead of being silently dropped. Batch/fallback retries were also reduced from 5 attempts with `attempt*3s` backoff to 3 attempts with a flat 1s backoff.
- **insightfinder_metric_project**: Fixed `Provider produced inconsistent result after apply` on `fetch_all_metrics_at_once` when the attribute was omitted from config. `Create` copied `req.Config` over the plan wholesale, which overwrote the schema-computed default (`false`) with `null` since the attribute is never returned by the API; the computed value from the plan is now preserved through that copy.

## [1.10.9] - 2026-08-18

### Added
- **insightfinder_metric_project**: New `fetch_all_metrics_at_once` attribute (Boolean, Optional, Computed, default `false`) controlling how `metric_configurations` alert settings are refreshed on read. Previously, reading `metric_configurations` always called `GetAllMetricSettings`, an unfiltered paginated sweep of every metric alert setting in the project, even when only one or two metrics were tracked — causing slow `plan`/`apply` on large projects. When `false` (the default), the provider now issues one `metricFilter`-scoped `componentmetricupdate` request per tracked metric instead, dispatched concurrently. Set to `true` to restore the old unfiltered-sweep behavior, which is faster when `metric_configurations` tracks most or all of the project's metrics.

## [1.10.8] - 2026-08-07

### Added
- **insightfinder_project**: New `rare_event_auto_incident_flag` attribute (Boolean, Optional, Computed) — automatically creates an incident for detected rare events. Maps to the `rareEventAutoIncidentFlag` field, which was previously absent from the `ProjectSettings` client struct and unsupported by the resource despite being accepted and returned by the project settings API.

## [1.10.7] - 2026-08-04

### Added
- **insightfinder_servicenow**: New `resolution_code_rules` attribute (List of Object, Optional) — ordered list of pattern-based rules that classify ServiceNow resolution/close codes as positive (`like`) or negative (`disLike`) feedback. Each entry has `pattern` (Required) and `outcome` (Required). Maps to the `resolutionCodeRules` field, which was previously absent from the `ServiceNowConfig` client struct and unsupported by the resource despite being accepted and returned by the `service-integration` API.

## [1.10.6] - 2026-08-03

### Added
- **insightfinder_system_settings**: New `project_level_dampening_periods` set attribute inside `notifications_settings`, distinct from `project_level_dampening_windows`. Each entry has `project` (Required), `customer` (Optional, defaults to the provider username), and `duration` (Required). Maps to the `projectLevelDampeningPeriods` field in the `healthviewsetting` API, which was previously absent from the `HealthViewSetting` client struct and silently stripped for every system in the account whenever `notifications_settings` was applied for any single system.

## [1.10.5] - 2026-07-20

### Added
- **insightfinder_system_settings**: Three new fields in `notifications_settings` to match previously-missing API fields in the `healthviewsetting` API:
  - `component_level_dampening` (Boolean, Optional, Computed) — enable component-level dampening. Maps to `componentLevelDampening`.
  - `metric_co_occurrence_buffer_ms` (Number, Optional, Computed) — metric co-occurrence buffer window in milliseconds. Maps to `metricCoOccurrenceBufferMs`.
  - `similarity_threshold` (Number, Optional, Computed) inside each `project_level_dampening_windows` entry — similarity threshold for the dampening window. Maps to `st`.
  - Fixes a data-loss bug where these three fields, previously absent from the `HealthViewSetting` client struct, were silently stripped for every system in the account whenever `notifications_settings` was applied for any single system (since `SetHealthViewSetting` round-trips all systems' settings through that struct).

## [1.10.4] - 2026-07-20

### Added
- **insightfinder_slack**: New `disable_slack_for_non_insightfinder_incidents` attribute (Boolean, Optional, Computed, default `false`) — suppresses Slack notifications for incidents that did not originate from InsightFinder. Sent as a top-level `disableSlackForNonInsightFinderIncidents` form field on create/update, and read back from the same key nested inside the API's `configs` JSON blob (alongside `projectConfigs`, `priorityUpgradeChannel`, and `priorityUpgradeWebhook`).

## [1.10.3] - 2026-07-17

### Added
- **insightfinder_project**: Four new optional attributes to match previously-missing API fields:
  - `model_match_threshold` (Number, Optional, Computed) — model match threshold for log pattern matching. Maps to `modelMatchThreshold`.
  - `model_keyword_segment_k` (Number, Optional, Computed) — number of keyword segments (K) used for the log model. Maps to `modelKeywordSegmentK`.
  - `disable_log_processing_flag` (Boolean, Optional, Computed) — disables log processing. Maps to `disableLogProcessingFlag`.
  - `incident_priority_cap_setting` (String/JSON, Optional, Computed) — caps for incident priority. Accepts a JSON-encoded object with `ticketCreationPriorityCap` and `suggestedPriorityCap` (both String). Maps to `incidentPriorityCapSetting` in the `watch-tower-setting` API.
- **insightfinder_metric_project**: New `incident_priority_cap_setting` attribute (String/JSON, Optional, Computed), same shape and API mapping as above.

## [1.10.2] - 2026-07-15

### Fixed
- **insightfinder_slack**: `Delete` now locates the integration to remove by matching system/username/webhook/channel against the list API (mirroring `Update`) instead of trusting the possibly-stale `id` stored in state, then removes it via `POST /api/external/v1/service-integration` with `operation=delete` and `service_id=Slack:{account}:SLACK`.
- **insightfinder_servicenow**: Fixed `Delete` sending the wrong `serviceProvider` value (`PagerDuty`, a copy-paste leftover) on the `POST /api/external/v1/service-integration` delete call — now correctly sends `ServiceNow`.

## [1.10.1] - 2026-07-07

### Added
- **insightfinder_slack**: Two new optional top-level attributes:
  - `priority_upgrade_channel` (String, Optional, Computed) — Slack channel to notify when an incident's priority is upgraded.
  - `priority_upgrade_webhook` (String, Sensitive, Optional, Computed) — Slack webhook URL to notify when an incident's priority is upgraded.
  - Sent as top-level `priorityUpgradeChannel`/`priorityUpgradeWebhook` form fields on create/update, and read back from the `priorityUpgradeChannel`/`priorityUpgradeWebhook` keys nested inside the API's `configs` JSON blob (alongside `projectConfigs`).

## [1.10.0] - 2026-07-04

### Added
- **insightfinder_slack**: New resource for managing InsightFinder Slack integrations.
  - Top-level attributes: `system_name`, `webhook` (Sensitive), `channel_name`, `options` (Set of String).
  - `project_configs` (List of Object) — per-project notification overrides: `project_name`, `channel`, `webhook` (Sensitive), `options`, `enable_consolidation_info_update`, `priority_levels`, and an optional `rule` block (`type`, `keyword`) to filter which alerts are sent.
  - Managed via `GET /api/external/v1/system/externalServlies/list?serviceProvider=Slack` (read), `POST /api/external/v1/service-integration` (create), and `POST /api/v2/update-ext-service-by-licenseKey` (update — authenticated with `X-User-Name`/`X-License-Key` headers instead of `X-API-Key`, and sent as a form-encoded body rather than a query string to avoid HTTP 414 errors with large `project_configs` lists).
  - `id` is the API-generated account ID; since the create API doesn't return it directly, it's determined by diffing the list of accounts for the system before and after creation.
  - `Create` first checks for an existing integration matching the same system, username, webhook, and channel — if found, it adopts and updates that integration instead of creating a duplicate.
  - `Update` locates the integration to modify by matching its prior system/webhook/channel identity (not the stored `id`) against the list of existing integrations, mirroring how the InsightFinder UI resolves updates.
- **generator**: `auto_generate_terraform.py` now also generates an environment-level `ENV/slack/` Terraform module from existing Slack integrations, mirroring the `ENV/servicenow/` module. Webhook values are inlined directly (no generated variables/secrets), one `.tf` file per integration.

## [1.9.10] - 2026-06-26

### Added
- **insightfinder_metric_project**: Two new fields in `metric_alert_settings` to match updated API:
  - `detection_anomaly_type` (Number, Optional, Computed) — anomaly detection type for the metric (any integer, e.g. `0`, `1`, `2`). Maps to `detectionAnomalyType` in the component metric update API.
  - `isComponetLevel` is now included in POST payloads automatically (derived from `component_name`; not a user-facing attribute).

## [1.9.9] - 2026-06-25

### Fixed
- **insightfinder_metric_project**: `metric_alert_settings` entries are now stored in alphabetical order by `component_name` (global entry first) when reading from the API, eliminating spurious plan diffs caused by the server returning component-level settings in a different order than the configuration.

## [1.9.8] - 2026-06-25

### Changed
- **insightfinder_metric_project**: `metric_configurations` read now fetches all metric alert settings in a single paginated bulk request (`GetAllMetricSettings`) instead of one API call per metric, significantly reducing plan/refresh latency for projects with many metrics.
- **insightfinder_metric_project**: Component escalation (`escalate_incident_components`) and ignored (`ignored_components`) API calls are now dispatched concurrently across metrics during apply, reducing apply time proportionally to the number of configured metrics.
- **insightfinder_metric_project**: Reduced the retry limit for transient 502 errors on the metric component endpoint from 5 attempts to 3, and changed the retry back-off from a linear 3 s × attempt delay to a fixed 500 ms delay.

## [1.9.7] - 2026-06-19

### Added
- **insightfinder_project**: New `incident_priority_by_anomaly_score_setting` attribute (String/JSON, Optional, Computed) — configures incident priority levels based on anomaly score ranges. Accepts a JSON-encoded object with `enabled` (Boolean) and `priorityScoreRangeMap` (Object mapping priority levels `"1"`–`"5"` to score range strings, e.g. `"10001-"`). Maps to `incidentPriorityByAnomalyScoreSetting` in the `logsummarysettings` API.
- **insightfinder_metric_project**: Same `incident_priority_by_anomaly_score_setting` attribute added for metric projects.

## [1.9.6] - 2026-06-12

### Added
- **insightfinder_system_settings**: Three new optional attributes inside `notifications_settings` for the `healthviewsetting` API:
  - `max_notification_delay_tolerance` (Number, Optional, Computed) — maximum delay tolerance for notifications in milliseconds (e.g. `10800000` = 3 hours). Maps to `maxNotificationDelayTolerance`.
  - `custom_consolidation_rules` (List of Object, Optional, Computed) — custom incident consolidation rules. Each rule has `project_entries` (projects + keyword/field conditions) and `field_correlations` (cross-project field key mappings used for consolidation matching). Maps to `customConsolidationRules`.
  - `metric_log_consolidation_configs` (List of Object, Optional, Computed) — metric-to-log project consolidation mappings. Each entry links a `metric_project_name` and `log_project_name` with a list of `field_keys` used to correlate incidents. Maps to `metricLogConsolidationConfigs`.

## [1.9.5] - 2026-06-05

### Added
- **insightfinder_metric_project**: New `mode` attribute (Number, Optional, Computed) — sets the process mode for the project (e.g., `mode = 4` for L2M). Maps to `processMode` in the metric project settings object, sent and read via the existing `watch-tower-setting` API alongside all other project settings.

## [1.9.4] - 2026-06-02

### Changed
- **insightfinder_metric_project**: `metric_configurations` is now a **map** instead of a list. The metric name is the map key; the `metric_name` field inside each entry has been removed. Existing configurations must be migrated to map syntax (see examples). This eliminates ordering-related plan diffs and makes per-metric lookup unambiguous.
- **insightfinder_metric_project**: `metric_configurations` values are now read back from the API on refresh (`Read`), so Terraform state stays in sync with server-side changes.
- **insightfinder_metric_project**: The following `metric_alert_settings` fields are now `Optional` only (no longer `Computed` with drift suppression): `detection_type`, `pattern_name_higher`, `pattern_name_lower`, `metric_type`, `is_flapping_result_only`, `incident_duration_threshold`, `enable_baseline_near_constance`, `compute_difference`. Unset fields will not produce plan diffs from API-returned defaults.

## [1.9.3] - 2026-05-27

### Fixed
- **insightfinder_project**: `data_filter` and `metric_name` were silently ignored in `json_parsers` entries when `json_flag = true`. These fields were missing from the `L2MJsonParser` client struct, the Terraform schema, and both the write and read conversion functions. They are now correctly serialized into the `regexInfo` payload sent to the API and read back on refresh, resolving both the missing values and the absent plan diff.

## [1.9.2] - 2026-05-15

### Added
- **insightfinder_system_settings**: Two new optional attributes inside `notifications_settings`:
  - `component_level_incident_consolidation` (Boolean, Optional, Computed) — enable component-level incident consolidation. Maps to `componentLevelIncidentConsolidation` in the health view setting API.
  - `enabled_consolidation_algorithms` (List of String, Optional, Computed) — list of consolidation algorithms to enable (e.g. `["derivedIncidents", "rcaChain", "contentBased", "metricInstanceTimestamp"]`). Maps to `enabledConsolidationAlgorithms` in the health view setting API.

### Fixed
- **insightfinder_project**: `log_label_settings = []` no longer causes a perpetual plan diff after the first apply. Previously, clearing all log labels caused the provider to write a null set to state (instead of an empty set), which Terraform interpreted as a missing value on every subsequent plan.

## [1.9.1] - 2026-05-14

### Added
- **insightfinder_servicenow**: New `department_id` attribute (String, Optional) — ServiceNow department ID to associate with created tickets. Maps to the `departmentId` field in both the POST params and the `configs` JSON returned by the GET API.
- **insightfinder_project**: Two new optional attributes inside each `json_key_settings` entry:
  - `service_now_notification_setting` (Boolean, Optional) — when `true`, the key is included in the `serviceNowNotificationSetting` map sent to the `logsummarysettings` API with `selected: true`
  - `service_now_notification_setting_display_name` (String, Optional) — display name for the ServiceNow notification setting entry; defaults to the `json_key` value when not set
- **insightfinder_project**: Two new top-level optional attributes for ServiceNow notification format strings:
  - `service_now_short_description_format` (String, Optional) — short description format string; maps to `serviceNowNotificationAdditionalSetting.shortDescriptionFormat`
  - `service_now_description_format` (String, Optional) — description format string; maps to `serviceNowNotificationAdditionalSetting.descriptionFormat`
  - Both fields are read back from the API on refresh; empty strings returned by the API are treated as null to avoid perpetual plan diffs when the fields are not set in config

### Removed
- **insightfinder_servicenow**: Removed `dampening_period` attribute — this field was not present in the ServiceNow API and had no effect. Use `trigger_window_in_mills` to control the event correlation window.

## [1.9.0] - 2026-05-12

### Added
- **insightfinder_project**: New `l2m_settings` attribute (Set of Objects, Optional) — configures log-to-metric (L2M) settings for a project, defining how log data is parsed and converted into metrics
  - Each entry targets a named metric project (`metric_project_name`, String, Required)
  - `json_flag` (Boolean, Optional) — when `true`, use JSON parsers; when `false`, use regex parsers
  - `enable_mapping` (Boolean, Optional) — enable key mapping for derived values
  - `regexs` (List of Objects, Optional) — regex-based parser entries; each supports: `metric_name_regex`, `metric_value_regex`, `base_value_key`, `instance_name_regex`, `container_name_regex`, `timestamp_regex`, `timestamp_format`, `data_filter`, `metric_name` (all String, Optional), `operation`, `aggregation_mode`, `aggregation_period`, `container_type` (all Number, Optional), `grouping_by_component` (Boolean, Optional)
  - `json_parsers` (List of Objects, Optional) — JSON-based parser entries; each supports: `metric_value_key`, `base_value_key`, `instance_name_key`, `container_name_key`, `timestamp_key`, `timestamp_format`, `additional_metric_name` (all String, Optional), `operation`, `aggregation_mode`, `aggregation_period`, `container_type` (all Number, Optional), `grouping_by_component` (Boolean, Optional), and `derived_value_model` (Object, Optional) with `base_value`, `actual_value` (String), `operation` (Number), `mapping_id_list` (List of String)
  - Stored as a **set** so order differences in the API response do not produce spurious plan diffs
  - Managed via `GET/POST /api/external/v1/logtometricsetting`

## [1.8.17] - 2026-05-12

### Fixed
- **insightfinder_metric_project**: Metric alert settings payload now uses `SetEscapeHTML(false)` during JSON marshaling, preventing Go's default HTML escaping from converting `->` to `>` in metric names (e.g., `alert->core->summary=...`). This was causing the `componentmetricupdate` API to return HTTP 204 and silently discard all settings.
- **insightfinder_metric_project**: `SetMetricSettings` and `postMetricComponent` now retry on HTTP 502 in addition to 204, handling transient backend unavailability immediately after project creation.

### Changed
- **insightfinder_metric_project**: `metric_configurations` is no longer `Computed` — Terraform will not read it back from the API or show drift for it. The state is preserved as configured.
- **insightfinder_metric_project**: Added drift suppression to the following `metric_alert_settings` attributes — when not set in config, API-returned values no longer cause plan diffs: `detection_type`, `pattern_name_higher`, `pattern_name_lower`, `rouge_value`, `metric_type`, `is_flapping_result_only`, `incident_duration_threshold`, `enable_baseline_near_constance`, `compute_difference`.
- **insightfinder_metric_project**: Added drift suppression to `ignored_components` and `escalate_incident_components` — components returned by the API no longer show as plan diffs when these lists are not set in config.

## [1.8.16] - 2026-05-04

### Added
- **insightfinder_metric_project**: New `enable_component_level_detection` attribute (Boolean, Optional, Computed) — enables component-level anomaly detection for metric projects. Maps to the `enableComponentLevelDetection` field in the project settings API.

## [1.8.15] - 2026-04-30

### Added
- **insightfinder_project**: Two new optional attributes inside each `json_key_settings` entry:
  - `notification_setting` (Boolean, Optional) — when `true`, the key is included in the `notificationSetting` map sent to the API with `selected: true`
  - `notification_setting_display_name` (String, Optional) — display name for the notification setting entry; defaults to the `json_key` value when not set

## [1.8.14] - 2026-04-27

### Fixed
- **insightfinder_metric_project**: Metric alert settings are now sent as a single batched POST request instead of one request per metric, significantly reducing API call volume on projects with many metrics.

### Changed
- **insightfinder_metric_project**: Updated `metric_alert_settings` POST payload to match the format expected by the API:
  - `anomalyGapToleranceDuration` (ms) is now sent as `anomalyGapToleranceDurationCount` (count = duration ÷ sampling interval), matching the web UI format.
  - `detectionType` now defaults to `"positive"` when the configured value is empty.
  - `cValueOverride` and `highCValueOverride` are now included in the POST payload (null when not set).

### Added
- **insightfinder_metric_project**: New `c_value_override` and `high_c_value_override` attributes inside `metric_alert_settings` (Int64, Optional, Computed) — per-metric overrides for anomaly sensitivity C values. Read from the GET API and written back on apply; null means the project-level default is used.

## [1.8.13] - 2026-04-24

### Added
- **insightfinder_system_settings**: New `ticket_open_time` attribute inside `notifications_settings` (Number, Optional, Computed) — time window in milliseconds for keeping a ticket open. Maps to the `ticketOpenTime` field in the `/api/external/v2/healthviewsetting` API.

## [1.8.12] - 2026-04-23

### Added
- **insightfinder_servicenow**: Two new fields inside each `project_configs` entry, matching updated API fields:
  - `enable_incident_resolve_update` (Boolean, Optional, Computed, default `false`) — controls whether ServiceNow incidents are updated when InsightFinder resolves the corresponding incident
  - `configuration_item` (String, Optional) — per-project ServiceNow CMDB configuration item; overrides the top-level `configuration_item` when set for a specific project
- **insightfinder_system_settings**: New `miscellaneous_settings` block — configures miscellaneous system framework settings via `/api/external/v1/systemframework`
  - `healthview_longterm` (Boolean, Optional, Computed): Enable long-term storage mode for the system health view. Written via `operation=hideOrOrderOrLongTerm`; reads current order before posting to avoid overwriting it.
  - `should_auto_share` (Boolean, Optional, Computed): Enable automatic sharing of system data
  - `rootcause_reverse_entry_filter_threshold` (Number, Optional, Computed): Threshold (0–100) for root cause reverse entry filtering
  - `enable_composite_timeline` (Boolean, Optional, Computed): Enable composite timeline view for the system
  - The last three fields are written together via `operation=systemFrameworkSetting` and read from the `systemSetting` JSON sub-field in the GET response
  - All four fields are read back from the `ownSystemArr` response of `GET /api/external/v1/systemframework`

## [1.8.11] - 2026-04-20

### Added
- **insightfinder_project**: New `mode` attribute (Number, Optional, Computed) — sets the process mode for the project via the dedicated `/api/v1/logdedicatedmode` API
  - Maps to the `processMode` field returned by the API
  - Read via GET and written via POST to `/api/v1/logdedicatedmode?userName=...&projectName=...&mode=...&licenseKey=...`

## [1.8.10] - 2026-04-14

### Added
- **insightfinder_system_settings**: New `project_level_dampening_windows` attribute inside `notifications_settings` (Set of Object, Optional) — configures per-project-pair dampening window overrides stored in the health view setting
  - Each entry has `source_project` (String, Required), `target_project` (String, Required), `duration` (Number, Required, milliseconds), `source_customer` (String, Optional, defaults to provider username), and `target_customer` (String, Optional, defaults to provider username)
  - Stored as a **set** so order differences in the API response do not produce spurious diffs
  - Omitting the attribute or setting it to `[]` clears all existing rules on the server
  - Maps to the `projectLevelDampeningWindows` field in the `/api/external/v2/healthviewsetting` API

## [1.8.9] - 2026-04-14

### Changed
- **insightfinder_servicenow**: Replaced flat `enable_ticket_creation` and `enable_ticket_update` attributes with the new `project_configs` map — ticket creation, update, and incident consolidation info settings are now configured per project
  - Added `project_configs` (Map of Object, Optional): maps each InsightFinder project name to an object with `enable_ticket_creation`, `enable_ticket_update`, and `enable_incident_consolidation_info_update` booleans
  - Removed `enable_ticket_creation` (Boolean) — superseded by `project_configs.<project>.enable_ticket_creation`
  - Removed `enable_ticket_update` (Boolean) — superseded by `project_configs.<project>.enable_ticket_update`
  - `projectConfigs` is now sent as a JSON object in the POST body to `/api/external/v1/service-integration`
  - Read now parses `projectConfigs` from the root-level API response with fallback to the embedded `configs` JSON string

## [1.8.8] - 2026-04-09

### Added
- **insightfinder_project**: New `service_now_import_flag` attribute inside `project_servicenow_settings` (Boolean, Optional, Computed) — controls whether importing data from ServiceNow is enabled for the project

## [1.8.7] - 2026-04-03

### Added
- **insightfinder_servicenow**: New `enable_ticket_update` attribute (Boolean, Optional, Computed, default `false`) — controls whether ServiceNow ticket update is enabled for the integration

## [1.8.6] - 2026-03-27

### Added
- **insightfinder_servicenow**: New `ticket_created_by_source_key` attribute (String, Optional) — ServiceNow field key used to filter when a ticket is created (e.g., `activity_due`)
- **insightfinder_servicenow**: New `ticket_created_by_source_value` attribute (String, Optional) — value matched against `ticket_created_by_source_key` to determine whether to create a ticket
- **insightfinder_servicenow**: New `configuration_item` attribute (String, Optional) — ServiceNow CMDB configuration item to associate with created tickets

## [1.8.5] - 2026-03-24

### Added
- **insightfinder_servicenow**: New `enable_ticket_creation` attribute (Boolean, Optional, Computed, default `false`) — controls whether ServiceNow ticket creation is enabled for the integration

### Fixed
- **insightfinder_servicenow**: `system_names` changed from a list to a set so that order differences between the config and the API response no longer produce a false diff in the Terraform plan
- **insightfinder_servicenow**: `content_option` no longer shows a perpetual diff when the API returns an empty array — null and empty set are now treated as equivalent
- **insightfinder_servicenow**: `enable_feedback_collect` was using the wrong API field name (`enableFeedbackCollect`) in the POST request; corrected to `enableServiceNowFeedbackCollect` so the value is now persisted properly

## [1.8.4] - 2026-03-23

### Added
- **insightfinder_project**: New `component_name_rule` attribute inside `project_servicenow_settings` (String, Optional, Computed) — sets the rule used to determine the component name from ServiceNow data

## [1.8.3] - 2026-03-18

### Added
- **insightfinder_project**: New `component_name_auto_overwrite` attribute (Boolean, Optional, Computed) — enables automatic overwrite of component names

## [1.8.2] - 2026-03-18

### Added
- **insightfinder_servicenow**: New `enable_feedback_collect` attribute (Boolean, Optional, default `false`) — controls whether ServiceNow feedback collection is enabled for the integration

## [1.8.1] - 2026-03-17

### Fixed
- **insightfinder_project**: Changed `json_key_settings`, `holiday_settings`, and `log_label_settings` from lists to sets so that order changes in the API response no longer produce a diff in the Terraform plan

## [1.8.0] - 2026-03-16

### Added
- **insightfinder_metric_project**: New resource for managing InsightFinder metric projects
  - Full CRUD support for metric projects via `/api/external/v1/watch-tower-setting`
  - Project creation via `/api/v1/check-and-add-custom-project` with `data_type`, `instance_type`, `project_cloud_type`, and `insight_agent_type`
  - All metric-specific detection tuning fields: `c_value`, `p_value`, `high_ratio_c_value`, `maximum_hint`, `dynamic_baseline_detection_flag`, `baseline_duration`, `positive_baseline_violation_factor`, `negative_baseline_violation_factor`, `enable_period_anomaly_filter`, `enable_ubl_detect`, `enable_cumulative_detect`, `enable_baseline_detection_double_verify`, `filter_by_anomaly_in_baseline_generation`, `anomaly_dampening`, `anomaly_gap_tolerance_count`
  - Gap filling and prediction fields: `enable_fill_gap`, `enable_store_filled_gap`, `gap_filling_training_data_length`, `enable_metric_data_prediction`, `prediction_training_data_length`, `prediction_correlation_sensitivity`, `enable_kpi_prediction`
  - Incident prediction and RCA fields: `incident_prediction_window`, `min_incident_prediction_window`, `incident_relation_search_window`, `incident_prediction_event_limit`, `root_cause_count_threshold`, `root_cause_probability_threshold`, `causal_prediction_setting`, `root_cause_rank_setting`, `maximum_root_cause_result_size`, `multi_hop_search_level`, `multi_hop_search_limit`
  - Instance down detection: `instance_down_threshold`, `instance_down_report_number`, `instance_down_enable`, `instance_down_ratio_threshold`, `show_instance_down`
  - Holiday settings management (create/update/delete via `/api/external/v1/holiday`)
  - Complex JSON fields: `linked_log_projects`, `component_metric_setting_overall_model_list`, `email_setting`, `instance_grouping_update`, `shared_usernames`, `webhook_header_list`
  - Full webhook configuration support
  - Import support via project name
  - **`metric_configurations`** block: Per-metric alert threshold and component operation settings
    - Each entry targets a named metric (`metric_name`) and supports:
    - `escalate_incident_components` (List of String): component names that escalate incidents for this metric
    - `ignored_components` (List of String): component names excluded from detection for this metric
    - `metric_alert_settings` (List of Objects): per-component (or global) alert threshold rows with full threshold bands (`threshold_alert_lower_bound`, `threshold_alert_upper_bound`, `incident_alert_lower_bound`, `incident_alert_upper_bound`, and their negative variants), detection flags (`is_kpi`, `is_flapping_result_only`, `fill_zero`, `compute_difference`, `enable_baseline_near_constance`), and display fields (`detection_type`, `pattern_name_higher`, `pattern_name_lower`, `metric_type`, `rouge_value`, `incident_duration_threshold`, `anomaly_gap_tolerance_duration`)
    - API endpoints: GET/POST `/api/external/v1/componentmetricupdate` for alert settings; GET/POST `/api/external/v1/metriccomponent` for escalate/ignore component operations

- **insightfinder_system_settings**: Extended `notifications_settings` with dedicated notification sub-blocks
  - **`system_down_notification`** block: Configures system-down email alerts via `/api/external/v2/systemdownsetting`
    - `enable_system_down_email_alert` (Boolean): Enable email when the system goes down
    - `email_dampening_period` (Number, ms): Minimum interval between repeated system-down emails
    - `email_set` (List of String): Recipient addresses for system-down notifications
  - **`daily_report_notification`** block: Configures daily insights report emails via `/api/external/v1/insightsreportsetting`
    - `enable_insights_report` (Boolean): Enable the daily summary email
    - `email_set` (List of String): Recipient addresses for the daily report
  - **`weekly_report_notification`** block: Configures weekly insights report emails (same API, `isDaily=false`)
    - `enable_insights_report` (Boolean): Enable the weekly summary email
    - `email_set` (List of String): Recipient addresses for the weekly report
  - **`instance_down_notification`** block (List): Per-project instance-down alert settings via `/api/external/v1/projects/update`
    - `project_name` (String, Required): The project to configure
    - `instance_down_enable` (Boolean): Enable instance-down detection for this project
    - `instance_down_dampening` (Number, ms): Dampening window between repeated instance-down alerts
    - `instance_down_threshold` (Number, ms): Duration before an instance is considered down
    - `instance_down_report_number` (Number): Number of down instances before an alert is sent
    - `instance_down_emails` (List of String): Recipient addresses for instance-down notifications

### Fixed
- **insightfinder_metric_project**: Fixed `false` boolean and `0` integer values being silently dropped from API requests
  - `populateMetricSettings` now builds `map[string]interface{}` directly instead of marshaling through a struct with `omitempty` tags
  - `UpdateMetricProject` now sends the settings map directly without double-marshaling through `MetricProjectSettings`
  - Affected fields included `enable_kpi_prediction`, `filter_by_anomaly_in_baseline_generation`, `show_instance_down`, `gap_filling_training_data_length`, `prediction_training_data_length`, and all other boolean/integer fields set to their zero values

- **insightfinder_project**: Fixed same `omitempty` bug where `false` booleans and `0` integers were dropped from API update requests
  - `populateSettings` now builds `map[string]interface{}` directly
  - `UpdateProject` now sends the settings map directly without the unnecessary double-marshal through `ProjectSettings`
  - Resolves issues where settings like `training_filter = false`, `enable_hot_event = false`, or any integer field set to `0` would not be applied

## [1.7.1] - 2026-03-12

### Changed
- **insightfinder_servicenow**: Extended resource with new fields and updated API integration
  - Added `service_now_field` (String, Optional): ServiceNow field to write integration content to (e.g., `u_probable_cause`)
  - Added `content_source` (String, Optional, Computed): ServiceNow content source field (e.g., `work_notes`). Defaults to `work_notes`
  - Added `trigger_window_in_mills` (Number, Optional): Trigger window in milliseconds (e.g., `604800000` for 7 days)
  - Added `table_mapping` (Map of String, Optional): Mapping of InsightFinder project names to ServiceNow table names
  - Changed `options` and `content_option` from `List` to `Set` type to avoid order-sensitivity drift
  - Removed `system_ids` computed attribute — system resolution is now handled internally
  - Updated `GetServiceNowConfig` to use the new `/api/external/v1/system/externalServlies/list` endpoint and match entries by `account` + `service_host`
  - Added `UpdateServiceNowTableMapping` client method using a dedicated PUT endpoint
  - `contentSource` and `serviceNowField` are now sent in the Create/Update API call
  - Auth type is inferred from `app_id`/`app_key` presence during Read

## [1.7.0] - 2026-03-11

### Added
- **insightfinder_project**: Extended `json_key_settings` with `dampening_field_setting` field
  - Added `dampening_field_setting` Boolean field to `json_key_settings` for dampening field management
  - Each JSON key now requires `json_key`, `type`, `summary_setting`, `metafield_setting`, and `dampening_field_setting` fields
  - `dampening_field_setting`: Boolean flag to include the field in the dampening field list, controlling which fields are used for alert dampening logic
  - Dampening field keys are collected alongside summary and metafield keys during Create/Update operations
  - All three setting types (`summarySetting`, `metaFieldSetting`, `dampeningFieldSetting`) are sent in a single POST to `/api/external/v1/logsummarysettings`
  - Read operation fetches `dampeningFieldSetting` array from API response and maps it back to state
  - Updated documentation and examples to demonstrate `dampening_field_setting` usage

- **insightfinder_system_settings**: Added documentation for `knowledgebase_settings` and `notifications_settings`
  - Added `docs/resources/system_settings.md` with full schema reference for both nested blocks
  - `knowledgebase_settings`: covers global KB fields (`enable_global_knowledge_base`, `satellite_system_set`, `composite_valid_threshold`, `timeline_top_k`, etc.) and incident prediction fields (`rule_active_threshold`, `rule_inactive_threshold`, `kb_training_length`, `tolerance`, etc.)
  - `notifications_settings`: covers health view display, alert thresholds, email dampening periods, per-event-type email toggles, recipient addresses, and the JSON-encoded map fields (`incident_count_threshold`, `assignment_map`)
  - Includes example usage blocks for full configuration, KB-only, and satellite system linking
  - Documents import behavior (`terraform import insightfinder_system_settings.example <system_name>`) and delete-only semantics

## [1.6.1] - 2026-02-27

### Fixed
- **insightfinder_project**: Fixed missing log label type mappings
  - Added support for `incidentFieldVerification` label type
  - Added support for `incidentPriority` label type
  - Updated label type to API field name mappings to include all label types
  - Fixes issue where incident field verification and incident priority labels were not properly handled

## [1.6.0] - 2026-02-26

### Added
- **insightfinder_project**: Extended `json_key_settings` with `metafield_setting` field
  - Added `metafield_setting` Boolean field to json_key_settings for metafield statistics management
  - Each JSON key now requires `json_key`, `type`, `summary_setting`, and `metafield_setting` fields
  - `metafield_setting`: Boolean flag to include the field in metafield statistics for enhanced log analysis
  - Both summary and metafield settings are collected separately during Create/Update operations
  - Both setting types are sent in a single API call with separate arrays for efficiency
  - Read operation fetches both settings from API and properly merges with configuration
  - Updated documentation and examples to demonstrate metafield_setting usage
  - Enables flexible statistics collection: track fields in summary stats, metafield stats, both, or neither

## [1.5.0] - 2026-02-20

### Added
- **insightfinder_project**: Added `json_key_settings` attribute for managing custom JSON fields in logs
  - New optional nested list to define custom JSON fields extracted from logs
  - Each JSON key requires `json_key`, `type`, and `summary_setting` fields
  - `json_key`: The JSON field name to extract from logs
  - `type`: The data type (e.g., `string`, `number`, `JSONArray`)
  - `summary_setting`: Boolean flag to include the field in summary statistics
  - Supports full CRUD operations via two separate endpoints:
    - `GET/POST /api/external/v1/logjsontype` for JSON key type management
    - `GET/POST /api/external/v1/logsummarysettings` for summary setting management
  - API response order is not relied upon; preserves configuration order in state
  - JSON keys are tracked by name to maintain consistent ordering across API calls
  - Updated documentation and examples to demonstrate JSON key configuration
  - Helps extract and analyze custom fields from structured JSON logs

## [1.4.1] - 2026-02-09

### Fixed
- **insightfinder_project**: Fixed holiday_settings order inconsistency issue
  - Holiday settings now preserve the order defined in configuration
  - Resolved "Provider produced inconsistent result after apply" errors
  - Read operation now maintains existing holiday order from state when refreshing
  - Prevents unnecessary plan changes due to reordering

## [1.4.0] - 2026-02-09

### Added
- **insightfinder_project**: Added `holiday_settings` attribute for managing project holidays
  - New optional nested list to define holiday periods for anomaly detection
  - Each holiday requires `name`, `start_date` (MM-DD format), and `end_date` (MM-DD format)
  - Holidays are automatically created, updated, and deleted to match configuration
  - Supports full CRUD operations via `/api/external/v1/holiday` endpoint
  - Holidays are sorted by name to maintain consistent ordering
  - Updated documentation and examples to demonstrate holiday configuration
  - Helps improve anomaly detection accuracy during expected holiday periods

## [1.3.2] - 2026-02-06

### Added
- **insightfinder_project**: Added `servicenow_table` field to `project_creation_config` for ServiceNow projects
  - New optional field in project creation configuration
  - When `project_cloud_type` is "ServiceNow", the `servicenow_table` field can be specified to set the ServiceNow table name
  - The field is passed as `tableName` parameter to the `/api/v1/check-and-add-custom-project` API endpoint
  - Backward compatible: only included in API request when project type is ServiceNow and the field has a value
  - Updated documentation and examples to demonstrate ServiceNow project creation with table configuration

## [1.3.1] - 2026-02-04

### Fixed
- **insightfinder_project**: Fixed panic when creating projects with nil JSON array fields
  - Added proper nil checks for `cdf_setting`, `log_to_log_setting_list`, `webhook_header_list`, and `shared_usernames` fields
  - Replaced unsafe type assertions with safe type checking using comma-ok idiom
  - Prevents "interface conversion: interface {} is nil, not []interface {}" panic errors
  - Resolves issue where projects would fail to create when these fields parsed to nil values

## [1.3.0] - 2026-02-03

### Added
- **insightfinder_project**: Added `project_servicenow_settings` attribute for ServiceNow integration
  - New optional nested object to configure ServiceNow third-party settings
  - Only applies when `project_cloud_type` is "ServiceNow" (case-insensitive)
  - Supports fields: `host`, `sysparm_query`, `proxy`, `servicenow_user`, `servicenow_password`, `instance_field`, `instance_field_regex`, `timestamp_format`, `client_id`, `client_secret`, and `additional_fields`
  - Automatically creates/updates ServiceNow integration via `/api/external/v1/thirdpartysetting` endpoint
  - Sensitive fields (`servicenow_password`, `client_secret`) are properly marked and protected

### Fixed
- **insightfinder_project**: Fixed log label drift detection and management
  - Implemented order-independent comparison for `log_label_settings` to prevent false drift detection when labels are reordered
  - Added automatic deletion of labels that exist in API but not in configuration
  - Labels added via UI are now properly detected as drift and can be removed via `terraform apply`
  - Fixed `DeleteLogLabels` function to properly send requests without double-marshaling JSON
  - Preserves original order in state when no actual changes occur
  
- **insightfinder_project**: Fixed "unknown value" error for non-ServiceNow projects
  - Explicitly set `project_servicenow_settings` to null for non-ServiceNow projects
  - Resolves "Provider returned invalid result object after apply" error
  - Ensures all computed values are known after create/update operations

## [1.2.1] - 2026-01-09

### Removed
- **insightfinder_project**: Completely removed `project_creation_type` attribute
  - Removed from resource schema definition
  - Removed from internal structs and client code
  - Removed from all test configurations
  - This field was not needed for project creation and has been eliminated to simplify the API

## [1.2.0] - 2026-01-07

### Fixed
- **insightfinder_project**: Fixed handling of optional `log_label_settings` attribute
  - Changed internal representation from Go slice to `types.List` to properly handle unknown values during plan phase
  - Projects can now be created without specifying `log_label_settings` attribute
  - Resolves "Value Conversion Error" when `log_label_settings` is not provided in configuration
  - Added proper null/unknown value checking before processing log label settings
  - Improved compatibility with Terraform Framework's type system

## [1.1.0] - 2026-01-07

### Fixed
- **insightfinder_project**: Fixed state drift issue with log_label_settings
  - Added support for missing label types: `featurelist`, `incidentlist`, `triagelist`, `anomalyFeature`, `dataFilter`, `instanceName`, `dataQualityCheck`, and `extractionBlacklist`
  - Implemented order-preserving logic to maintain user-specified order of log_label_settings from configuration
  - Prevents false change detection when API returns labels in different order than specified in Terraform configuration
  - Resolves issue where `terraform plan` would continuously show changes even after `terraform apply`
  - Removed unused wrapper function to fix linter errors

## [1.0.1] - 2026-01-07

### Fixed
- **insightfinder_project**: Fixed state drift issue with log_label_settings
  - Added support for missing label types: `featurelist`, `incidentlist`, `triagelist`, `anomalyFeature`, `dataFilter`, `instanceName`, `dataQualityCheck`, and `extractionBlacklist`
  - Implemented order-preserving logic to maintain user-specified order of log_label_settings from configuration
  - Prevents false change detection when API returns labels in different order than specified in Terraform configuration
  - Resolves issue where `terraform plan` would continuously show changes even after `terraform apply`

## [1.0.0] - 2026-01-05

### Added

#### Resources
- **insightfinder_project**: Comprehensive project management with full configuration support
  - Project creation with data type, instance type, and cloud type configuration
  - Watch tower settings for anomaly detection and alerting
  - Email notifications and webhook configurations
  - Log processing settings and anomaly detection parameters
  - LLM evaluation settings for AI/ML projects
  - Incident prediction and root cause analysis configuration
  
- **insightfinder_servicenow**: ServiceNow integration management
  - Support for both OAuth and Basic authentication
  - System-level integration with multiple systems support
  - Configurable dampening periods and alert options
  - Content options for incident details
  - Automatic system name to ID resolution
  
- **insightfinder_jwt_config**: JWT authentication configuration
  - System-level JWT token management
  - Secure secret storage (marked as sensitive)
  - Automatic system name resolution
  - Deletion support via empty string configuration
  
- **insightfinder_log_labels**: Log filtering and labeling
  - Whitelist/blacklist configuration
  - Training whitelist for model optimization
  - Pattern naming rules
  - Field-based and regex-based filtering

#### Data Sources
- **insightfinder_project**: Query existing project configurations
  - Full project details retrieval
  - Watch tower settings access
  - Log label settings access
  
- **insightfinder_systems**: List and query available systems
  - System framework information
  - System display names and IDs
  - Owner information

#### Features
- **Provider Configuration**
  - Base URL configuration for different environments
  - Username and license key authentication
  - Environment variable support
  - Secure credential handling

- **Client Library**
  - Comprehensive API client with retry logic
  - System name to ID resolution helpers
  - JWT configuration management
  - ServiceNow integration API
  - Project management API
  - Log labels API

- **Developer Experience**
  - Development override support
  - Detailed debug logging with tflog
  - Comprehensive error messages
  - Import state support for all resources

### Technical Details

#### Dependencies
- Terraform Plugin Framework v1.4+
- Go 1.21+
- Terraform >= 1.0

#### Architecture
- Built with Terraform Plugin Framework (modern approach)
- Structured client library for API interactions
- Resource-specific validation and error handling
- State preservation for stable plan/apply cycles

#### Known Limitations
- ServiceNow integration requires system to exist before configuration
- JWT secrets must be at least 6 characters
- Log labels must be associated with existing projects
- Some project settings are computed and cannot be modified directly

### Security
- All sensitive fields (passwords, secrets, keys) marked as sensitive
- No credentials logged in debug output
- Secure HTTPS communication with InsightFinder API

## [Unreleased]

### Planned
- Terraform acceptance tests
- Additional data sources for metrics and logs
- Enhanced error messages with remediation hints
- Support for bulk operations
- Rate limiting and retry strategies

---

## Version History

- **1.9.0** - Added `l2m_settings` (log-to-metric) attribute to `insightfinder_project`
- **1.8.12** - Added `miscellaneous_settings` block to `insightfinder_system_settings`
- **1.8.11** - Added `mode` attribute to `insightfinder_project`
- **1.8.9** - Replaced flat `enable_ticket_creation`/`enable_ticket_update` with per-project `project_configs` map in `insightfinder_servicenow`
- **1.8.8** - Added `service_now_import_flag` to `insightfinder_project` ServiceNow settings
- **1.8.0** - Added `insightfinder_metric_project` resource; fixed `omitempty` zero-value bug in both metric and log project updates
- **1.7.0** - Added `dampening_field_setting` to `json_key_settings`; fixed system settings and email_setting generation in CLI tool
- **1.0.0** - Initial release with core functionality

[1.9.0]: https://github.com/insightfinder/terraform-provider-insightfinder/releases/tag/v1.9.0
[1.8.9]: https://github.com/insightfinder/terraform-provider-insightfinder/releases/tag/v1.8.9
[1.8.8]: https://github.com/insightfinder/terraform-provider-insightfinder/releases/tag/v1.8.8
[1.8.0]: https://github.com/insightfinder/terraform-provider-insightfinder/releases/tag/v1.8.0
[1.7.0]: https://github.com/insightfinder/terraform-provider-insightfinder/releases/tag/v1.7.0
[1.0.0]: https://github.com/insightfinder/terraform-provider-insightfinder/releases/tag/v1.0.0
[1.8.12]: https://github.com/insightfinder/terraform-provider-insightfinder/releases/tag/v1.8.12
[Unreleased]: https://github.com/insightfinder/terraform-provider-insightfinder/compare/v1.9.0...HEAD
