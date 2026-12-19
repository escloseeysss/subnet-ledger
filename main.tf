terraform {
  required_version = ">= 1.6.0"
}

locals {
  # Only explicit slot numbers affect addresses. Names are stable for_each keys.
  pairs       = setproduct(keys(var.tiers.slots), keys(var.zones.slots))
  subnet_bits = var.tiers.bits + var.zones.bits
  subnets = {
    for pair in local.pairs : "${pair[0]}/${pair[1]}" => {
      tier = pair[0]
      zone = pair[1]
      cidr = try(cidrsubnet(
        var.vpc_cidr,
        local.subnet_bits,
        var.tiers.slots[pair[0]] * pow(2, var.zones.bits) + var.zones.slots[pair[1]]
      ), null)
    }
  }
}

output "subnets" {
  description = "Subnet plan keyed by tier/zone, suitable for for_each."
  value       = local.subnets

  precondition {
    condition     = can(cidrsubnet(var.vpc_cidr, local.subnet_bits, 0))
    error_message = "The VPC prefix plus tier and zone bits cannot exceed 32."
  }
}
