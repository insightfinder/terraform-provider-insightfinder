# Copyright (c) InsightFinder Inc.
# SPDX-License-Identifier: MPL-2.0

# Basic Authentication
resource "insightfinder_servicenow" "basic" {
  account        = "admin"
  service_host   = "https://dev12345.service-now.com/"
  password       = var.servicenow_password
  system_names   = ["Production"]
  options        = ["Root Cause"]
  content_option = ["SUMMARY"]
  auth_type      = "basic"
}

# OAuth Authentication
resource "insightfinder_servicenow" "oauth" {
  account        = "admin"
  service_host   = "https://dev12345.service-now.com/"
  password       = var.servicenow_password
  app_id         = var.servicenow_app_id
  app_key        = var.servicenow_app_key
  system_names   = ["Production", "Staging"]
  options        = ["Root Cause", "Prediction"]
  content_option = ["SUMMARY", "DESCRIPTION"]
  auth_type      = "oauth"
}

# Full configuration with all optional fields
resource "insightfinder_servicenow" "full" {
  account      = "serviceaccount"
  service_host = "https://company.service-now.com/"
  password     = var.servicenow_password
  system_names = [
    "Production-US-East",
    "Production-US-West",
    "Production-EU"
  ]
  options        = ["Root Cause", "Prediction"]
  content_option = ["SUMMARY", "DESCRIPTION", "IMPACT"]
  auth_type      = "basic"

  # Optional proxy
  proxy = "http://proxy.company.com:8080"

  # Write content to a custom ServiceNow field
  service_now_field = "u_probable_cause"

  # Write the LLM resolution recommendation to a custom ServiceNow field
  service_now_llm_recommendation_field = "u_probable_cause"

  # Use comments instead of work notes
  content_source = "comments"

  # Only correlate events within a 7-day window
  trigger_window_in_mills = 604800000

  # Enable feedback collection from ServiceNow
  enable_feedback_collect = true

  # Filter ticket creation by a specific field value
  ticket_created_by_source_key   = "activity_due"
  ticket_created_by_source_value = "xyzzz"

  # Associate created tickets with a CMDB configuration item
  configuration_item = "My-Server-CI"

  # Associate tickets with a ServiceNow department
  department_id = "9c777c281bd335906f2ca797b04bcb9e"

  # Per-project ticket configuration
  project_configs = {
    "my-project" = {
      enable_ticket_creation                    = true
      enable_ticket_update                      = true
      enable_incident_consolidation_info_update = false
      enable_incident_resolve_update            = true
      enable_incident_field_sync                = true
      enable_metric_value_update                = true
      enable_ticket_state_sync                  = true
      configuration_item                        = "My-Server-CI"
    }
    "another-project" = {
      enable_ticket_creation                    = false
      enable_ticket_update                      = false
      enable_incident_consolidation_info_update = true
      enable_incident_resolve_update            = false
      enable_incident_field_sync                = false
      enable_metric_value_update                = false
      enable_ticket_state_sync                  = false
      configuration_item                        = "Another-Server-CI"
    }
  }

  # Map InsightFinder projects to ServiceNow tables
  table_mapping = {
    "my-project"      = "incident"
    "another-project" = "problem"
  }

  # Classify resolution codes as positive/negative feedback
  resolution_code_rules = [
    {
      pattern = "^(Could Not Replicate|No Fault Found|No Trouble Found)"
      outcome = "disLike"
    },
    {
      pattern = "^Solved"
      outcome = "like"
    },
  ]
}

variable "servicenow_password" {
  description = "ServiceNow account password"
  type        = string
  sensitive   = true
}

variable "servicenow_app_id" {
  description = "ServiceNow OAuth application ID"
  type        = string
  sensitive   = true
}

variable "servicenow_app_key" {
  description = "ServiceNow OAuth application key"
  type        = string
  sensitive   = true
}
