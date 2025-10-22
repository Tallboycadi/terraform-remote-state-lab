variable "region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region"
}

variable "project_prefix" {
  type        = string
  default     = "clif-remote-state"
  description = "Prefix for resource names"
}
