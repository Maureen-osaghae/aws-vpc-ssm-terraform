variable "vpc_endpoints" {
  type        = list(string)
  description = "List of vpc endpoints to create"
  default     = ["ssm", "ssmmessages", "ec2messages"]
}
