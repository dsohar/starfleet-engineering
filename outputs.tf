output "builder_public_ip" {
  description = "Elastic IP address of the builder instance"
  value       = aws_eip.builder.public_ip
}

output "ssh_private_key_path" {
  description = "Path to the private key on this computer"
  value       = pathexpand("~/.ssh/starfleet-builder")
}

output "builder_security_group_id" {
  description = "Security group ID for the builder"
  value       = aws_security_group.builder.id
}