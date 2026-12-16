#!/bin/bash
# install_jenkins.sh — runs automatically on first boot (EC2 user data), as root.
# Output is logged to /var/log/cloud-init-output.log on the instance.
set -euxo pipefail

# Update the OS
dnf update -y

# Jenkins needs Java (17 or 21). Amazon Corretto is AWS's build of OpenJDK.
dnf install -y java-21-amazon-corretto-headless fontconfig git

# Add the official Jenkins LTS (stable) repository and its signing key
curl -fsSL -o /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key

# Install Jenkins and start it now and on every reboot
dnf install -y jenkins
systemctl daemon-reload
systemctl enable --now jenkins
