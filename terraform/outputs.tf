output "instance_public_ip" {  # FIXED: { not (
  value       = aws_instance.server.public_ip
  description = "Public IP of the EC2 instance")
}
}