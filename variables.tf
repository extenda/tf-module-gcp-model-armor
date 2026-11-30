variable "project_id" {
  description = "The GCP project ID to create the template in."
  type        = string
}

variable "template_id" {
  description = "ID of the template. Letters, numbers, underscores and hyphens, max 63 characters."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_-]{1,63}$", var.template_id))
    error_message = "template_id must be 1-63 characters and contain only letters, numbers, underscores and hyphens."
  }
}

variable "location" {
  description = "Location of the template, for example eu, us or europe-west4."
  type        = string
  default     = "eu"
}

variable "labels" {
  description = "Labels to set on the template."
  type        = map(string)
  default     = {}
}

variable "enforcement_type" {
  description = "INSPECT_ONLY only logs matches in Cloud Logging, INSPECT_AND_BLOCK also returns the verdict in the sanitize API response."
  type        = string
  default     = "INSPECT_ONLY"

  validation {
    condition     = contains(["INSPECT_ONLY", "INSPECT_AND_BLOCK"], var.enforcement_type)
    error_message = "enforcement_type must be INSPECT_ONLY or INSPECT_AND_BLOCK."
  }
}

variable "rai_filters" {
  description = "Responsible AI filters, map of filter type to confidence level. Leave a filter type out to disable it."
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
  description = "Prompt injection and jailbreak filter."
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
  description = "Whether to detect malicious URLs (first 256 URLs only)."
  type        = bool
  default     = true
}

variable "sdp_filter" {
  description = "Sensitive Data Protection filter. Set inspect_template (and optionally deidentify_template) to use advanced detection instead of basic detection."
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

variable "log_template_operations" {
  description = "Whether to log template operations (create, update, delete)."
  type        = bool
  default     = true
}

variable "log_sanitize_operations" {
  description = "Whether to log sanitize operations to Cloud Logging."
  type        = bool
  default     = true
}

variable "multi_language_detection" {
  description = "Whether to detect the language before filtering, improves non-English results."
  type        = bool
  default     = false
}
