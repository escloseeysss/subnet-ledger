module "network" {
  source   = "../.."
  vpc_cidr = "10.42.0.0/16"
  tiers = {
    bits  = 4
    slots = { edge = 0, app = 2, data = 6 }
  }
  zones = {
    bits  = 4
    slots = { eu-west-1a = 0, eu-west-1b = 1, eu-west-1c = 2 }
  }
}

output "cidr_by_tier_and_zone" {
  value = { for key, subnet in module.network.subnets : key => subnet.cidr }
}
