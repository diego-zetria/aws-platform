include "root" {
    path = find_in_parent_folders("root.hcl")
}

terraform {
    source = "${get_parent_terragrunt_dir("root")}../../_stacks/route53_records"
}

inputs = {
    dns_records = [
        # MX record for myorg.ai
        # {
        #     domain  = "myorg.ai"
        #     type    = "MX"
        #     ttl     = 300
        #     values  = ["1 SMTP.GOOGLE.COM"]
        #     zone_id = "myorg.ai"
        # },
        
        # # TXT records for myorg.ai - fixed values to match how they're stored in AWS
        # {
        #     domain  = "myorg.ai"
        #     type    = "TXT"
        #     ttl     = 300
        #     values  = [
        #         "atlassian-domain-verification=HDquRBz96SYota7z/VZjwnKIp003btaFyJsgUi1j6P1ZJk3D/tfomkF2l44aD43h",
        #         "google-site-verification=ejOovWqySRzdZVm4EeY7v_oZHL0AWxhJbZLj-hDpFQU",
        #         "slack-domain-verification=o9fFHs6bVlSbM2a2prO49Lc0"
        #     ]
        #     zone_id = "myorg.ai"
        # }
    ]
}