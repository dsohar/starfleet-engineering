resource "terraform_data" "cert_manager_token" {
  triggers_replace = [
    aws_instance.builder.id,
    aws_eip.builder.public_ip
  ]

  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]

    command = "bash '${path.module}/scripts/install-cert-manager-token.sh' '${aws_eip.builder.public_ip}'"
  }
}
