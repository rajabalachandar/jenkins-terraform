# main.tf
# The actual infrastructure: an AMI lookup, an SSH key, a firewall, and the EC2 instance.

# 1) Find the newest Amazon Linux 2023 AMI. AWS publishes its ID in a public SSM parameter,
#    so we never hard-code an AMI ID that goes stale.
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# 2) Use the default VPC that every new AWS account comes with.
data "aws_vpc" "default" {
  default = true
}

# 3) Upload your SSH public key so you can log in to the instance.
resource "aws_key_pair" "jenkins" {
  key_name   = "jenkins-key"
  public_key = file(pathexpand(var.public_key_path))
}

# 4) Security group = the instance's firewall.
resource "aws_security_group" "jenkins" {
  name        = "jenkins-sg"
  description = "SSH and Jenkins UI from my IP only"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.jenkins.id
  description       = "SSH from my IP"
  cidr_ipv4         = var.my_ip_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "jenkins_ui" {
  security_group_id = aws_security_group.jenkins.id
  description       = "Jenkins web UI from my IP"
  cidr_ipv4         = var.my_ip_cidr
  ip_protocol       = "tcp"
  from_port         = 8080
  to_port           = 8080
}

resource "aws_vpc_security_group_egress_rule" "all_out" {
  security_group_id = aws_security_group.jenkins.id
  description       = "Allow all outbound (package downloads, plugins, git)"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# 5) The EC2 instance itself.
resource "aws_instance" "jenkins" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type
  key_name               = aws_key_pair.jenkins.key_name
  vpc_security_group_ids = [aws_security_group.jenkins.id]

  # Runs once, as root, on first boot: installs Java + Jenkins (see the script).
  user_data                   = file("${path.module}/install_jenkins.sh")
  user_data_replace_on_change = true

  root_block_device {
    volume_size = var.root_volume_gb
    volume_type = "gp3"
    encrypted   = true
  }

  # Require IMDSv2 (a security best practice).
  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "jenkins-server"
  }
}
