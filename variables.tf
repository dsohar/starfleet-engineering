variable "allowed_ip" {
  description = "Allowed public IPv4 range in CIDR notation, for example 203.0.113.42/32"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.allowed_ip))
    error_message = "allowed_ip must be a valid IPv4 CIDR block, for example 203.0.113.42/32."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "m7g.xlarge"
}

variable "ubuntu_ami_name_pattern" {
  description = "Name pattern used to find the Ubuntu AMI"
  type        = string
  default     = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"
}

variable "availability_zone" {
  description = "Availability Zone for the public subnet"
  type        = string
  default     = "us-east-1a"
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone ID for danielsohar.com"
  type        = string
}