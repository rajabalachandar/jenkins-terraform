# outputs.tf
# Values Terraform prints after `terraform apply` (see them again any time with `terraform output`).

output "public_ip" {
  value = aws_instance.jenkins.public_ip
}

output "jenkins_url" {
  value = "http://${aws_instance.jenkins.public_ip}:8080"
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/id_ed25519 ec2-user@${aws_instance.jenkins.public_ip}"
}

output "get_admin_password" {
  value = "ssh -i ~/.ssh/id_ed25519 ec2-user@${aws_instance.jenkins.public_ip} sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
}
