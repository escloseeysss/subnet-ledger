variable "vpc_cidr" {
  type        = string
  nullable    = false
  description = "IPv4 network in canonical CIDR notation."

  validation {
    condition = try(
      can(cidrnetmask(var.vpc_cidr)) &&
      var.vpc_cidr == format("%s/%d", cidrhost(var.vpc_cidr, 0), tonumber(split("/", var.vpc_cidr)[1])),
      false
    )
    error_message = "Use an IPv4 network address such as 10.42.0.0/16, with all host bits clear."
  }
}

variable "tiers" {
  type = object({
    bits  = number
    slots = map(number)
  })
  nullable    = false
  description = "High subnet bits and permanent slot numbers for application tiers."

  validation {
    condition = try(
      var.tiers.bits >= 0 && var.tiers.bits <= 32 && floor(var.tiers.bits) == var.tiers.bits &&
      length(var.tiers.slots) > 0 &&
      length(distinct(values(var.tiers.slots))) == length(var.tiers.slots) &&
      alltrue([for k, n in var.tiers.slots :
        can(regex("^[a-z0-9][a-z0-9_-]*$", k)) && n >= 0 && n < pow(2, var.tiers.bits) && floor(n) == n
      ]), false
    )
    error_message = "Use whole tier bits (0–32) and unique integer slots from 0 to 2^bits - 1. Provide at least one lowercase tier name using letters, digits, hyphens or underscores."
  }
}

variable "zones" {
  type = object({
    bits  = number
    slots = map(number)
  })
  nullable    = false
  description = "Low subnet bits and permanent slot numbers for availability zones."

  validation {
    condition = try(
      var.zones.bits >= 0 && var.zones.bits <= 32 && floor(var.zones.bits) == var.zones.bits &&
      length(var.zones.slots) > 0 &&
      length(distinct(values(var.zones.slots))) == length(var.zones.slots) &&
      alltrue([for k, n in var.zones.slots :
        can(regex("^[a-z0-9][a-z0-9_-]*$", k)) && n >= 0 && n < pow(2, var.zones.bits) && floor(n) == n
      ]), false
    )
    error_message = "Use whole zone bits (0–32) and unique integer slots from 0 to 2^bits - 1. Provide at least one lowercase zone name using letters, digits, hyphens or underscores."
  }
}
