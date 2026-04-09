output "instance_public_ip" {
  description = "Public IP address of the CMS server"
  value       = aws_instance.cms_server.public_ip
}

output "instance_public_dns" {
  description = "Public DNS of the CMS server"
  value       = aws_instance.cms_server.public_dns
}

output "frontend_url" {
  description = "URL to access the CMS frontend"
  value       = "http://${aws_instance.cms_server.public_ip}:5173"
}

output "backend_url" {
  description = "URL to access the backend API"
  value       = "http://${aws_instance.cms_server.public_ip}:8000"
}

output "swagger_docs_url" {
  description = "URL to access Swagger API docs"
  value       = "http://${aws_instance.cms_server.public_ip}:8000/docs"
}

output "ssh_command" {
  description = "SSH command to connect to the server"
  value       = "ssh -i ~/.ssh/${var.key_pair_name}.pem ec2-user@${aws_instance.cms_server.public_ip}"
}
