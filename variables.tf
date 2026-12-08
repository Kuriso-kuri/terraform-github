variable "github_owner" {
  description = "GitHub account that owns the educational repository."
  type        = string
}

variable "collaborator_login" {
  description = "GitHub login of the consenting classmate who will review the PR."
  type        = string
}

variable "webhook_url" {
  description = "Temporary HTTPS endpoint for synthetic educational events."
  type        = string
  sensitive   = true
}
