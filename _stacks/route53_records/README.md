# AWS Route53 Records Terraform Module

This Terraform module manages DNS records in existing AWS Route53 hosted zones. It provides a flexible way to create, update, and import various types of DNS records while dynamically looking up the hosted zone IDs based on domain names.

## Features

- Create and manage multiple DNS records across different hosted zones
- Support for all common DNS record types (A, AAAA, CNAME, MX, TXT, etc.)
- Advanced routing policies (weighted, latency-based, geolocation, failover)
- Alias records for pointing to AWS resources
- Dynamic lookup of hosted zone IDs from domain names
- Ability to import existing records into Terraform state

## Usage

### Basic Configuration

```hcl
# terragrunt.hcl
include "root" {
    path = find_in_parent_folders("root.hcl")
}

terraform {
    source = "${get_parent_terragrunt_dir("root")}../../_stacks/route53_records"
}

inputs = {
    dns_records = [
        # A record
        {
            domain  = "example.com"
            type    = "A"
            ttl     = 300
            values  = ["192.168.1.1"]
            zone_id = "example.com"  # Just the domain name, module will look up the zone ID
        },
        
        # CNAME record
        {
            domain  = "www.example.com"
            type    = "CNAME"
            ttl     = 300
            values  = ["example.com"]
            zone_id = "example.com"
        },
        
        # MX record
        {
            domain  = "example.com"
            type    = "MX"
            ttl     = 300
            values  = ["10 mail.example.com"]
            zone_id = "example.com"
        },
        
        # TXT record
        {
            domain  = "example.com"
            type    = "TXT"
            ttl     = 300
            values  = [
                "v=spf1 include:_spf.example.com ~all",
                "verification=abcdef123456"
            ]
            zone_id = "example.com"
        }
    ]
}
```

### Advanced Records

#### Alias Record (Pointing to AWS Resources)

```hcl
{
    domain  = "app.example.com"
    type    = "A"
    zone_id = "example.com"
    alias = {
        name                   = "dualstack.my-lb-1234567890.us-east-1.elb.amazonaws.com"
        zone_id                = "Z35SXDOTRQ7X7K"  # ELB zone ID, not your hosted zone ID
        evaluate_target_health = true
    }
}
```

#### Weighted Routing

```hcl
{
    domain         = "test.example.com"
    type           = "A"
    ttl            = 300
    values         = ["192.168.1.5"]
    zone_id        = "example.com"
    set_identifier = "primary"
    weighted_routing_policy = {
        weight = 80
    }
}
```

#### Geolocation Routing

```hcl
{
    domain         = "geo.example.com"
    type           = "A"
    ttl            = 300
    values         = ["192.168.1.7"]
    zone_id        = "example.com"
    set_identifier = "europe"
    geolocation_routing_policy = {
        continent = "EU"
    }
}
```

## Importing Existing Records

To import existing records into your Terraform state:

1. Configure the records in your Terragrunt file
2. Run the following import commands:

```bash
# Get the Zone ID
ZONE_ID=$(aws route53 list-hosted-zones-by-name --dns-name example.com --query "HostedZones[0].Id" --output text | sed 's/\/hostedzone\///')

# Import A record
terragrunt import 'module.dns_records["example.com_A"].aws_route53_record.this' "${ZONE_ID}_example.com_A"

# Import CNAME record
terragrunt import 'module.dns_records["www.example.com_CNAME"].aws_route53_record.this' "${ZONE_ID}_www.example.com_CNAME"
```

### TXT Record Considerations

When importing TXT records, be aware of how quotes are handled:

- In the AWS console, TXT records may appear with quotes
- In Terraform state, they may be stored without the escaped quotes
- Your configuration should match how they're stored in the state

After importing, run `terragrunt plan` to verify the configuration matches the imported records.

## Variables

### Stack Module Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| dns_records | List of DNS records to create | list(object) | [] |

### Individual Record Module Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| domain | The domain name for the record | string | |
| record_type | The record type (A, AAAA, CNAME, MX, etc.) | string | |
| ttl | The TTL for the record | number | null |
| records | The record values | list(string) | null |
| zone_id | The domain name of the hosted zone | string | |
| set_identifier | Unique identifier for routing policies | string | null |
| health_check_id | ID of health check for the record | string | null |
| alias_attributes | Alias record configuration | object | null |
| weighted_routing_policy | Weighted routing policy configuration | object | null |
| latency_routing_policy | Latency routing policy configuration | object | null |
| geolocation_routing_policy | Geolocation routing policy configuration | object | null |
| failover_routing_policy | Failover routing policy configuration | object | null |

## Outputs

| Name | Description |
|------|-------------|
| records | Map of created DNS records with details |

## Notes

- The hosted zones must already exist in your AWS account
- The AWS provider must have permissions to read hosted zone information
- Set a unique `set_identifier` when using routing policies
- For alias records targeting AWS resources, use the target resource's zone ID

## Requirements

- Terraform >= 0.14.0
- AWS Provider >= 3.0.0
- Terragrunt >= 0.28.0