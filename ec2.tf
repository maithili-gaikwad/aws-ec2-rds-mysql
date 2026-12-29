data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "tls_private_key" "ec2" {
  count     = var.existing_key_name == "" ? 1 : 0
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "ec2" {
  count      = var.existing_key_name == "" ? 1 : 0
  key_name   = "${var.project_name}-key"
  public_key = tls_private_key.ec2[0].public_key_openssh
}

resource "local_sensitive_file" "private_key" {
  count           = var.existing_key_name == "" ? 1 : 0
  content         = tls_private_key.ec2[0].private_key_pem
  filename        = "${path.module}/${var.project_name}-key.pem"
  file_permission = "0400"
}

resource "aws_instance" "client" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.ec2_instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.ec2.id]
  key_name                    = var.existing_key_name != "" ? var.existing_key_name : aws_key_pair.ec2[0].key_name
  associate_public_ip_address = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  user_data = <<-EOF
    #!/bin/bash
    set -euo pipefail
    dnf update -y
    dnf install -y mariadb105

    cat <<'SCRIPT' > /home/ec2-user/connect-rds.sh
    #!/bin/bash
    mysql -h "${aws_db_instance.mysql.address}" -P "${aws_db_instance.mysql.port}" -u "${var.db_username}" -p "${var.db_name}"
    SCRIPT

    chmod +x /home/ec2-user/connect-rds.sh
    chown ec2-user:ec2-user /home/ec2-user/connect-rds.sh
  EOF

  depends_on = [aws_db_instance.mysql]

  tags = {
    Name = "${var.project_name}-ec2"
  }
}
