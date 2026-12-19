variables {
  vpc_cidr = "10.42.0.0/16"
  tiers    = { bits = 4, slots = { edge = 0, app = 2 } }
  zones    = { bits = 4, slots = { west = 0, east = 1 } }
}

run "baseline" {
  command = plan
  assert {
    condition = (
      alltrue([for key, cidr in {
        "edge/west" = "10.42.0.0/24"
        "edge/east" = "10.42.1.0/24"
        "app/west"  = "10.42.32.0/24"
        "app/east"  = "10.42.33.0/24"
      } : output.subnets[key].cidr == cidr]) &&
      output.subnets["app/east"].tier == "app" &&
      output.subnets["app/east"].zone == "east" &&
      length(output.subnets) == 4
    )
    error_message = "Expected four named /24 networks, with the zone in the low four bits."
  }
}

run "stable_after_reorder_and_insert" {
  command = plan
  variables {
    tiers = { bits = 4, slots = { app = 2, audit = 1, edge = 0 } }
    zones = { bits = 4, slots = { east = 1, central = 15, west = 0 } }
  }
  assert {
    condition = alltrue([for key, cidr in {
      "edge/west" = "10.42.0.0/24"
      "edge/east" = "10.42.1.0/24"
      "app/west"  = "10.42.32.0/24"
      "app/east"  = "10.42.33.0/24"
    } : output.subnets[key].cidr == cidr])
    error_message = "Adding a tier and zone changed an existing allocation."
  }
  assert {
    condition     = length(distinct([for _, s in output.subnets : s.cidr])) == 9
    error_message = "Each tier and zone pair must get a distinct subnet."
  }
}

run "last_slot" {
  command = plan
  variables {
    tiers = { bits = 4, slots = { app = 15 } }
    zones = { bits = 4, slots = { east = 15 } }
  }
  assert {
    condition     = output.subnets["app/east"].cidr == "10.42.255.0/24"
    error_message = "The final slot should reach the end of the VPC."
  }
}

run "single_zone" {
  command = plan
  variables {
    zones = { bits = 0, slots = { local = 0 } }
  }
  assert {
    condition     = output.subnets["app/local"].cidr == "10.42.32.0/20"
    error_message = "A zero-bit zone should preserve the full tier range."
  }
}

run "duplicate_tiers" {
  command = plan
  variables {
    tiers = { bits = 4, slots = { app = 1, edge = 1 } }
  }
  expect_failures = [var.tiers]
}

run "duplicate_zones" {
  command = plan
  variables {
    zones = { bits = 4, slots = { east = 1, west = 1 } }
  }
  expect_failures = [var.zones]
}

run "zone_spills_into_next_tier" {
  command = plan
  variables {
    zones = { bits = 4, slots = { east = 0, west = 16 } }
  }
  expect_failures = [var.zones]
}

run "tier_outside_vpc" {
  command = plan
  variables {
    tiers = { bits = 4, slots = { edge = 16 } }
  }
  expect_failures = [var.tiers]
}

run "negative_slot" {
  command = plan
  variables {
    zones = { bits = 4, slots = { west = -1 } }
  }
  expect_failures = [var.zones]
}

run "fractional_slot" {
  command = plan
  variables {
    tiers = { bits = 4, slots = { edge = 0.5 } }
  }
  expect_failures = [var.tiers]
}

run "reject_ipv6" {
  command = plan
  variables {
    vpc_cidr = "2001:db8::/32"
  }
  expect_failures = [var.vpc_cidr]
}

run "reject_host_bits" {
  command = plan
  variables {
    vpc_cidr = "10.42.1.0/16"
  }
  expect_failures = [var.vpc_cidr]
}

run "prefix_too_long" {
  command = plan
  variables {
    vpc_cidr = "10.42.0.0/25"
  }
  expect_failures = [output.subnets]
}
