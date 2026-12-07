locals {
  vertex_ai_enabled = var.vertex_ai.mode != "disabled"
  sdp_advanced      = var.sdp_filter.enabled && var.sdp_filter.inspect_template != null
}

resource "google_model_armor_floorsetting" "this" {
  parent                           = var.parent
  location                         = "global"
  enable_floor_setting_enforcement = var.enforce_template_conformance
  integrated_services              = local.vertex_ai_enabled ? ["AI_PLATFORM"] : null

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

  dynamic "ai_platform_floor_setting" {
    for_each = local.vertex_ai_enabled ? [1] : []
    content {
      # The provider allows only one of inspect_only and inspect_and_block to be set.
      inspect_only         = var.vertex_ai.mode == "inspect_only" ? true : null
      inspect_and_block    = var.vertex_ai.mode == "inspect_and_block" ? true : null
      enable_cloud_logging = var.vertex_ai.cloud_logging
    }
  }

  floor_setting_metadata {
    multi_language_detection {
      enable_multi_language_detection = var.multi_language_detection
    }
  }

  lifecycle {
    precondition {
      condition     = can(regex("^projects/", var.parent)) || !local.vertex_ai_enabled
      error_message = "Vertex AI screening can only be set on a project floor setting (parent = projects/<id>)."
    }
  }
}
