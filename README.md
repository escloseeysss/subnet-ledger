![Subnet Ledger](assets/cover.svg)

[![CI](https://github.com/escloseeysss/subnet-ledger/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/escloseeysss/subnet-ledger/actions/workflows/ci.yml)

Plan IPv4 subnets for a VPC with Terraform or OpenTofu. Each tier and zone has a permanent slot, so adding a new zone leaves existing CIDRs in place.

## Try it locally

Choose one CLI. CI verifies both Terraform 1.13.5 and OpenTofu 1.11.4.

```sh
make test demo TF=tofu       # OpenTofu
make test demo               # Terraform
```

Use `make demo` to print the nine CIDRs or `make test` to check formatting, validate the module and run the plan-only tests. Set `TF=tofu` on either command for OpenTofu.

The [regional example](examples/regional/main.tf) uses a local module. All calculations run offline without providers, state backends or cloud credentials.

## Reserve space for growth

```hcl
module "network" {
  source   = "./subnet-ledger"
  vpc_cidr = "10.42.0.0/16"
  tiers    = { bits = 4, slots = { edge = 0, app = 2, data = 6 } }
  zones    = { bits = 4, slots = { eu-west-1a = 0, eu-west-1b = 1 } }
}
```

Four bits for each dimension turn a /16 into /24s. The subnet number is `tier_slot × 2^zone_bits + zone_slot`. Adding `audit = 1` fills the gap before `app`.

| Key | Original plan | With audit |
| --- | --- | --- |
| edge/eu-west-1a | 10.42.0.0/24 | 10.42.0.0/24 |
| audit/eu-west-1a | — | 10.42.16.0/24 |
| app/eu-west-1b | 10.42.33.0/24 | 10.42.33.0/24 |

Use `module.network.subnets` with `for_each`. Each value contains `tier`, `zone` and `cidr`. Names form the keys, so a rename may require a state move.

Treat the VPC range, bit widths and assigned slots as permanent. The module rejects duplicate or out-of-range slots within a dimension and prefixes beyond /32. It cannot detect past allocations or provider-specific limits. Review the plan before reusing a vacant slot.
