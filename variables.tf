variable "allowed_ip" {
  description = "Public IPv4 address"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "m7i-flex.large"
}

variable "ubuntu_ami_name_pattern" {
  description = "Name pattern used to find the Ubuntu AMI"
  type        = string
  default     = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
}