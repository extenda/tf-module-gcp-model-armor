variable "parent" {
  description = "Resource the floor setting applies to: projects/<id>, folders/<id> or organizations/<id>."
  type        = string

  validation {
    condition     = can(regex("^(projects|folders|organizations)/[^/]+$", var.parent))
    error_message = "parent must be projects/<id>, folders/<id> or organizations/<id>."
  }
}

variable "enforce_template_conformance" {
  description = "Whether to reject templates that are weaker than this floor setting."
  type        = bool
  default     = true
}

variable "rai_filters" {
  description = "Minimum Responsible AI filters, map of filter type to confidence level. Leave a filter type out to not require it."
  type        = map(string)
  default = {
    HATE_SPEECH       = "MEDIUM_AND_ABOVE"
    HARASSMENT        = "MEDIUM_AND_ABOVE"
    SEXUALLY_EXPLICIT = "MEDIUM_AND_ABOVE"
    DANGEROUS         = "MEDIUM_AND_ABOVE"
  }

  validation {
    condition = alltrue([
      for filter_type in keys(var.rai_filters) :
      contains(["HATE_SPEECH", "HARASSMENT", "SEXUALLY_EXPLICIT", "DANGEROUS"], filter_type)
    ])
    error_message = "rai_filters keys must be HATE_SPEECH, HARASSMENT, SEXUALLY_EXPLICIT or DANGEROUS."
  }

  validation {
    condition = alltrue([
      for confidence_level in values(var.rai_filters) :
      contains(["LOW_AND_ABOVE", "MEDIUM_AND_ABOVE", "HIGH"], confidence_level)
    ])
    error_message = "rai_filters values must be LOW_AND_ABOVE, MEDIUM_AND_ABOVE or HIGH."
  }
}

variable "pi_and_jailbreak_filter" {
  description = "Minimum prompt injection and jailbreak filter."
  type = object({
    enabled          = optional(bool, true)
    confidence_level = optional(string, "MEDIUM_AND_ABOVE")
  })
  default  = {}
  nullable = false

  validation {
    condition     = contains(["LOW_AND_ABOVE", "MEDIUM_AND_ABOVE", "HIGH"], var.pi_and_jailbreak_filter.confidence_level)
    error_message = "pi_and_jailbreak_filter.confidence_level must be LOW_AND_ABOVE, MEDIUM_AND_ABOVE or HIGH."
  }
}

variable "malicious_uri_filter_enabled" {
  description = "Whether the malicious URL filter is required."
  type        = bool
  default     = true
}

variable "sdp_filter" {
  description = "Sensitive Data Protection filter. Not checked for template conformance, only used for the automatic Vertex AI screening. Set inspect_template (and optionally deidentify_template) to use advanced detection instead of basic detection."
  type = object({
    enabled             = optional(bool, true)
    inspect_template    = optional(string)
    deidentify_template = optional(string)
  })
  default  = {}
  nullable = false

  validation {
    condition     = var.sdp_filter.deidentify_template == null || var.sdp_filter.inspect_template != null
    error_message = "sdp_filter.deidentify_template requires sdp_filter.inspect_template."
  }
}

variable "vertex_ai" {
  description = "Automatic screening of all Vertex AI (Gemini) calls. Only for a projects/<id> parent. mode is disabled, inspect_only or inspect_and_block."
  type = object({
    mode          = optional(string, "disabled")
    cloud_logging = optional(bool, true)
  })
  default  = {}
  nullable = false

  validation {
    condition     = contains(["disabled", "inspect_only", "inspect_and_block"], var.vertex_ai.mode)
    error_message = "vertex_ai.mode must be disabled, inspect_only or inspect_and_block."
  }
}

variable "multi_language_detection" {
  description = "Whether to detect the language before filtering, improves non-English results."
  type        = bool
  default     = false
}
