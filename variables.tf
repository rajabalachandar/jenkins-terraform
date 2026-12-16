# variables.tf
# Inputs you can change without touching the main code. Set them in terraform.tfvars.

variable "region" {
  description = "AWS region to launch into"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance size"
  type        = string
  default     = "c7i-flex.large" # 2 vCPU, 4 GiB RAM
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR form, e.g. 203.0.113.10/32. Only this IP can reach SSH and Jenkins."
  type        = string
}

variable "public_key_path" {
  description = "Path to the SSH public key you will log in with"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "root_volume_gb" {
  description = "Size of the root disk in GiB (Free Tier covers up to 30 GiB of EBS)"
  type        = number
  default     = 20
}
