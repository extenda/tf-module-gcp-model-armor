output "id" {
  description = "Full resource name: projects/<project>/locations/<location>/templates/<template_id>."
  value       = google_model_armor_template.this.id
}

output "template_id" {
  description = "ID of the template."
  value       = google_model_armor_template.this.template_id
}

output "location" {
  description = "Location of the template."
  value       = google_model_armor_template.this.location
}
