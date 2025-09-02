variable "lab_vpc" {
  description = "Configuration for the lab VPC"
  type = object({
    cidr_block         = string
    availability_zones = list(string)
    tags               = map(string)
    # Optional fields (can be omitted in root module)
    enable_dns_hostnames = optional(bool, true)
    enable_dns_support   = optional(bool, true)
  })
}
