variable "allowed_ip" {
  description = "Public IPv4 address"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the builder"
  type        = string
  default     = "m7i-flex.large"
}