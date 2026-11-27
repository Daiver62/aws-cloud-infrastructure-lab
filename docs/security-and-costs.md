# Security and cost considerations

## Public repository hygiene

Before publishing, remove or redact AWS account IDs, resource IDs, live endpoints, public/private IPs, usernames where identifying, email addresses, personal bookmarks and any credentials. Never commit SSH private keys, AWS access keys, passwords or configuration files containing secrets. A `.gitignore` is a safeguard, not a substitute for inspecting staged changes and screenshots.

## Lab trade-offs

- EC2 and RDS access was limited to a trusted IPv4 /32 through security groups; public network reachability is still a lab compromise.
- The S3 website intentionally grants anonymous reads. It does not grant anonymous writes or bucket listing. Native website endpoints are HTTP only.
- No Terraform, CI/CD pipeline, CloudFront distribution or production availability design was deployed in this version.

## Before leaving the lab running

- Preserve screenshots and any required database exports first.
- Confirm whether the instructor needs a live demonstration.
- Stop EC2 and RDS when not needed. EBS storage and RDS storage/backup charges can continue. RDS automatically restarts after seven consecutive days stopped.
- S3 has no stop button; storage, requests and applicable transfer charges can continue. If a live site is not required, remove its public policy and restore all four bucket-level Block Public Access settings. Delete resources only after explicit confirmation that they are no longer needed.
- When finished, review remaining EBS volumes, snapshots, IP addresses, RDS backups and S3 objects. Review AWS Billing and configure a budget alert as appropriate.

References: [EC2 instance lifecycle](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-instance-lifecycle.html), [RDS temporary stop](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_StopInstance.html), [S3 website permissions](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteAccessPermissionsReqd.html).
