output "ec2_instance_id" {
  description = "ID of the EC2 instance."
  value       = aws_instance.client.id
}

output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance."
  value       = aws_instance.client.public_ip
}

output "rds_endpoint" {
  description = "Hostname of the RDS MySQL instance."
  value       = aws_db_instance.mysql.address
}

output "rds_port" {
  description = "Port of the RDS MySQL instance."
  value       = aws_db_instance.mysql.port
}

output "db_name" {
  description = "Initial MySQL database name."
  value       = var.db_name
}

output "db_username" {
  description = "Master username for RDS MySQL."
  value       = var.db_username
}

output "generated_key_path" {
  description = "Path to the locally generated SSH private key (empty if using an existing key pair)."
  value       = var.existing_key_name == "" ? local_sensitive_file.private_key[0].filename : ""
}

output "ssh_command" {
  description = "Command to SSH into the EC2 instance."
  value       = "ssh -i ${var.existing_key_name == "" ? "${var.project_name}-key.pem" : "<path-to-your-key.pem>"} ec2-user@${aws_instance.client.public_ip}"
}

output "rds_login_from_ec2_command" {
  description = "Command to run on EC2 to log in to RDS MySQL (or run ./connect-rds.sh on EC2)."
  value       = "mysql -h ${aws_db_instance.mysql.address} -P ${aws_db_instance.mysql.port} -u ${var.db_username} -p ${var.db_name}"
}
