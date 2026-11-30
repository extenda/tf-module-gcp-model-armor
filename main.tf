locals {
  sdp_advanced = var.sdp_filter.enabled && var.sdp_filter.inspect_template != null
}

resource "google_model_armor_template" "this" {
  project     = var.project_id
  location    = var.location
  template_id = var.template_id
  labels      = var.labels

  filter_config {
    dynamic "rai_settings" {
      for_each = length(var.rai_filters) > 0 ? [1] : []
      content {
        dynamic "rai_filters" {
          for_each = var.rai_filters
          content {
            filter_type      = rai_filters.key
            confidence_level = rai_filters.value
          }
        }
      }
    }

    pi_and_jailbreak_filter_settings {
      filter_enforcement = var.pi_and_jailbreak_filter.enabled ? "ENABLED" : "DISABLED"
      confidence_level   = var.pi_and_jailbreak_filter.confidence_level
    }

    malicious_uri_filter_settings {
      filter_enforcement = var.malicious_uri_filter_enabled ? "ENABLED" : "DISABLED"
    }

    sdp_settings {
      # Basic and advanced detection are mutually exclusive.
      dynamic "basic_config" {
        for_each = local.sdp_advanced ? [] : [1]
        content {
          filter_enforcement = var.sdp_filter.enabled ? "ENABLED" : "DISABLED"
        }
      }

      dynamic "advanced_config" {
        for_each = local.sdp_advanced ? [1] : []
        content {
          inspect_template    = var.sdp_filter.inspect_template
          deidentify_template = var.sdp_filter.deidentify_template
        }
      }
    }
  }

  template_metadata {
    enforcement_type        = var.enforcement_type
    log_template_operations = var.log_template_operations
    log_sanitize_operations = var.log_sanitize_operations

    multi_language_detection {
      enable_multi_language_detection = var.multi_language_detection
    }
  }
}
