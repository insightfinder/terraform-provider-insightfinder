terraform {
  required_providers {
    insightfinder = {
      source  = "insightfinder/insightfinder"
      version = "~> 1.9"
    }
  }
}

provider "insightfinder" {
  base_url    = "https://app.insightfinder.com"
  username    = var.username
  license_key = var.license_key
}

# Knowledge base settings only
resource "insightfinder_system_settings" "kb_only" {
  system_name = "my-production-system"

  knowledgebase_settings = {
    enable_global_knowledge_base      = true
    composite_valid_threshold         = 900000
    timeline_top_k                    = 50
    enable_ignore_instance_prediction = true
    prediction_source                 = 0
    share_system_type                 = 1
    action_execution_time             = 15
    auto_fix_validation_window        = 1
    filter_self_to_self               = true
    rule_source_type                  = 0
    satellite_system_set              = jsonencode([])

    rule_active_threshold            = 0.8
    rule_inactive_threshold          = 0.1
    rule_active_condition            = 0
    false_positive_tolerance         = 1
    kb_training_length               = 172800000
    tolerance                        = 0.08
    enable_insensitive_rule_matching = true
  }
}

# Notifications with system down, daily/weekly reports, and instance down alerts
resource "insightfinder_system_settings" "with_notifications" {
  system_name = "my-production-system"

  notifications_settings = {
    prediction_email                       = "alerts@example.com"
    enable_incident_prediction_email_alert = true
    enable_incident_detection_email_alert  = true
    enable_root_cause_email_alert          = true
    root_cause_email                       = "rca@example.com"
    incident_detection_email               = "incidents@example.com"
    alert_email                            = "alerts@example.com"
    health_alert_email                     = "health@example.com"
    alert_health_score                     = 0.5
    aggregation_interval                   = 10
    email_dampening_period                 = 59280000
    alerts_email_dampening_period          = 3600000
    prediction_email_dampening_period      = 3600000
    incident_dampening_window              = 59220000
    ticket_open_time                       = 59940000
    order                                  = 0
    hide_flag                              = false
    enable_splunk_export                   = false
    only_send_with_rca                     = false
    enable_system_down_email_alert         = false
    enable_alerts_email                    = false
    enable_health_email_alert              = false
    alert_frequency                        = 0
    incident_count_threshold               = jsonencode({})
    assignment_map                         = jsonencode({})
    component_level_incident_consolidation = true
    enabled_consolidation_algorithms       = ["derivedIncidents", "rcaChain", "contentBased", "metricInstanceTimestamp"]

    # System down notifications (via dedicated /api/external/v2/systemdownsetting API)
    system_down_notification = {
      enable_system_down_email_alert = true
      email_dampening_period         = 3600000
      email_set                      = ["oncall@example.com", "ops@example.com"]
    }

    # Daily insights report emails
    daily_report_notification = {
      enable_insights_report = true
      email_set              = ["manager@example.com", "team@example.com"]
    }

    # Weekly insights report emails
    weekly_report_notification = {
      enable_insights_report = true
      email_set              = ["executive@example.com", "manager@example.com"]
    }

    # Per-project instance down alerts
    instance_down_notification = [
      {
        project_name                = "production-metrics"
        instance_down_enable        = true
        instance_down_dampening     = 1800000
        instance_down_threshold     = 300000
        instance_down_report_number = 2
        instance_down_emails        = ["oncall@example.com"]
      },
      {
        project_name                = "staging-metrics"
        instance_down_enable        = false
        instance_down_dampening     = 3600000
        instance_down_threshold     = 600000
        instance_down_report_number = 5
        instance_down_emails        = []
      }
    ]

    # Project-level dampening window overrides
    project_level_dampening_windows = [
      {
        source_project = "change-detection-project"
        target_project = "change-detection-project"
        duration       = 21600000
      },
      {
        source_project  = "llm-trace-project"
        target_project  = "change-detection-project"
        source_customer = "admin"
        target_customer = "admin"
        duration        = 28800000
      }
    ]

    # Project-level dampening period overrides
    project_level_dampening_periods = [
      {
        project  = "change-detection-project"
        duration = 3600000
      }
    ]
  }
}

# Custom consolidation rules, metric-log configs, and max notification delay tolerance
resource "insightfinder_system_settings" "with_consolidation" {
  system_name = "my-production-system"

  notifications_settings = {
    aggregation_interval                   = 10
    order                                  = 0
    hide_flag                              = false
    enable_splunk_export                   = false
    only_send_with_rca                     = false
    enable_system_down_email_alert         = false
    enable_incident_prediction_email_alert = true
    enable_incident_detection_email_alert  = true
    enable_alerts_email                    = false
    enable_health_email_alert              = false
    enable_root_cause_email_alert          = false
    prediction_email                       = ""
    alert_email                            = ""
    health_alert_email                     = ""
    incident_detection_email               = ""
    root_cause_email                       = ""
    alert_health_score                     = 0.0
    alert_frequency                        = 0
    email_dampening_period                 = 3600000
    alerts_email_dampening_period          = 3600000
    prediction_email_dampening_period      = 3600000
    incident_dampening_window              = 14400000
    ticket_open_time                       = 5400000
    incident_count_threshold               = jsonencode({})
    assignment_map                         = jsonencode({})
    component_level_incident_consolidation = false
    enabled_consolidation_algorithms       = ["contentBased", "metricInstanceTimestamp", "consolidationCustom"]

    # Limit component-level consolidation to these components (empty = every component)
    component_level_incident_consolidation_components = ["checkout", "payments"]
    component_level_dampening_components              = []

    # Set to false to stop dampened incidents from absorbing other incidents
    enable_consolidation_for_dampened_incident = true

    # Per-project email options
    email_config_per_project = {
      "backend-metrics" = {
        send_metric_description_for_log_to_metric_incident = true
      }
    }

    # Maximum delay before a notification must be sent regardless of dampening
    max_notification_delay_tolerance = 10800000

    # Per-project knowledge base sensitivity overrides
    local_kb_sensitivities = jsonencode([
      {
        p   = "backend-metrics"
        u   = "admin"
        s   = 2
        m   = 0
        d   = 43
        sa  = false
        cc  = {}
        udc = []
        crp = []
        sc  = []
      }
    ])

    # Minimum delta threshold for anomaly score notifications
    anomaly_score_notification_min_delta = 43

    # Per-project notification delay overrides
    notification_delay_config = jsonencode({
      e = true
      d = 3300000
      u = "admin"
      p = {
        "backend-metrics" = { d = 3300000 }
      }
    })

    # Dependency-based incident consolidation (sn = disabled, lw = lookback window in ms)
    dependency_consolidation_setting = jsonencode({
      sn = false
      lw = 1020000
    })

    # Custom rules that consolidate incidents from specific projects when conditions match
    custom_consolidation_rules = [
      {
        # Run this rule before all other consolidation algorithms
        priority = true
        project_entries = [
          {
            project_name = "frontend-logs"
            conditions = [
              {
                type    = "fieldName"
                keyword = "alert->options->severity=critical"
              },
              {
                type    = "content"
                keyword = "OutOfMemoryError"
              }
            ]
          },
          {
            project_name = "backend-metrics"
            conditions = [
              {
                type    = "fieldName"
                keyword = "region=us-east-1"
              }
            ]
          }
        ]
        field_correlations = [
          {
            project_field_keys = [
              {
                project_name = "frontend-logs"
                type         = "fieldName"
                field_key    = "alert->server->host"
              },
              {
                project_name = "backend-metrics"
                type         = "fieldName"
                field_key    = "hostname"
              }
            ]
          },
          {
            project_field_keys = [
              {
                project_name = "frontend-logs"
                type         = "content"
              },
              {
                project_name = "backend-metrics"
                type         = "content"
              }
            ]
          }
        ]
      }
    ]

    # Link metric and log projects so their incidents are consolidated together
    metric_log_consolidation_configs = [
      {
        metric_project_name = "backend-metrics"
        log_project_name    = "frontend-logs"
        field_keys          = ["alert->server->ip", "alert->asset->asset_id"]
      }
    ]
  }
}

# Full configuration with both KB and extended notifications
resource "insightfinder_system_settings" "full" {
  system_name = "my-production-system"

  knowledgebase_settings = {
    enable_global_knowledge_base      = true
    composite_valid_threshold         = 900000
    timeline_top_k                    = 50
    enable_ignore_instance_prediction = true
    prediction_source                 = 0
    share_system_type                 = 1
    action_execution_time             = 15
    auto_fix_validation_window        = 1
    filter_self_to_self               = true
    rule_source_type                  = 0
    satellite_system_set              = jsonencode([])

    rule_active_threshold            = 0.8
    rule_inactive_threshold          = 0.1
    rule_active_condition            = 0
    false_positive_tolerance         = 1
    kb_training_length               = 172800000
    tolerance                        = 0.08
    enable_insensitive_rule_matching = true
  }

  notifications_settings = {
    prediction_email                       = "alerts@example.com"
    enable_incident_prediction_email_alert = true
    enable_incident_detection_email_alert  = true
    alert_health_score                     = 0.5
    aggregation_interval                   = 10
    email_dampening_period                 = 59280000
    alerts_email_dampening_period          = 3600000
    prediction_email_dampening_period      = 3600000
    incident_dampening_window              = 59220000
    ticket_open_time                       = 59940000
    order                                  = 0
    hide_flag                              = false
    enable_splunk_export                   = false
    only_send_with_rca                     = false
    enable_system_down_email_alert         = false
    enable_alerts_email                    = false
    enable_health_email_alert              = false
    enable_root_cause_email_alert          = false
    alert_frequency                        = 0
    incident_count_threshold               = jsonencode({})
    assignment_map                         = jsonencode({})
    component_level_incident_consolidation = true
    enabled_consolidation_algorithms       = ["derivedIncidents", "rcaChain", "contentBased", "metricInstanceTimestamp"]

    system_down_notification = {
      enable_system_down_email_alert = true
      email_dampening_period         = 3600000
      email_set                      = ["oncall@example.com"]
    }

    daily_report_notification = {
      enable_insights_report = true
      email_set              = ["reports@example.com"]
    }

    weekly_report_notification = {
      enable_insights_report = true
      email_set              = ["reports@example.com"]
    }

    instance_down_notification = [
      {
        project_name                = "production-metrics"
        instance_down_enable        = true
        instance_down_dampening     = 1800000
        instance_down_threshold     = 300000
        instance_down_report_number = 1
        instance_down_emails        = ["oncall@example.com"]
      }
    ]

    project_level_dampening_windows = [
      {
        source_project = "production-metrics"
        target_project = "production-metrics"
        duration       = 21600000
      }
    ]
  }

  miscellaneous_settings = {
    healthview_longterm                      = false
    should_auto_share                        = true
    rootcause_reverse_entry_filter_threshold = 99
    enable_composite_timeline                = true
  }

  feedback_learning_setting = {
    enabled              = true
    instance_level       = true
    min_vote_count       = 3
    confidence_threshold = 80
    block_expiry_days    = 30
  }
}

variable "username" {
  description = "InsightFinder username"
  type        = string
  sensitive   = true
}

variable "license_key" {
  description = "InsightFinder license key"
  type        = string
  sensitive   = true
}
