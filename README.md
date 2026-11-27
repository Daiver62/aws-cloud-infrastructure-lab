# AWS Cloud Infrastructure & Deployment Lab

A hands-on cloud engineering project demonstrating the deployment, configuration, security and validation of three independent AWS services: EC2, RDS and S3.

**Status:** Lab implementation completed and validated on November 27, 2026. This repository documents the implementation; it is not a live-service availability guarantee.

## Architecture

```mermaid
flowchart TB
    admin[Administrator workstation / Debian]
    sql[HeidiSQL client]
    visitor[Web browser]
    git[Public GitHub template] --> deb[Debian: Git and TAR]
    deb -->|SCP| win[Windows workstation]
    win -->|File upload| shell[CloudShell / AWS CLI]
    subgraph aws[AWS - us-east-2 Ohio]
        ec2[EC2 t3.micro / Amazon Linux 2023]
        docker[Docker / Tetris container]
        ec2 --> docker
        rds[(RDS MySQL 8.4 / db.t4g.micro)]
        s3[(S3 / static website)]
    end
    admin -->|SSH 22 / HTTP 80 - trusted IP| ec2
    sql -->|MySQL 3306 / TLS - trusted IP| rds
    shell -->|AWS CLI / S3 API| s3
    visitor -->|HTTP / public object reads| s3
```

The services are separate demonstrations, not a single integrated application. EC2 and RDS do not exchange application data in this lab.

## Implementation and results

| Service | Implementation | Observed validation |
| --- | --- | --- |
| EC2 | Amazon Linux 2023, t3.micro, Docker, Tetris container exposed on TCP 80 | Container running; HTTP 200; application opened in browser |
| RDS | MySQL 8.4.11, db.t4g.micro, Single-AZ, encrypted storage, HeidiSQL | TCP connectivity, successful database connection, negotiated TLS cipher and three sample SQL records |
| S3 | General purpose bucket, SSE-S3, static website, read-only public policy | Five objects (261.1 KiB), HTTP 200 from the website endpoint, rendered website in Chrome |
## Deployment Evidence

### Amazon EC2 — Docker Deployment

Docker service enabled, container running, and successful HTTP validation.

![Docker validation](evidence/ec2-docker.png)

Tetris application running on Amazon EC2.

![Tetris application](evidence/ec2-tetris.png)

### Amazon RDS — MySQL Database

Encrypted database connection verified through TLS.

![TLS verification](evidence/rds-tls.png)

Successful SQL query retrieving three sample records.

![MySQL query results](evidence/rds-query.png)

### Amazon S3 — Static Website Hosting

Static website successfully deployed using AWS CLI and CloudShell.

![S3 static website](evidence/s3-website.png)

- [CLI deployment and HTTP validation](evidence/s3-deployment.txt)
- [Complete evidence documentation](evidence/README.md)
## Engineering decisions

- Scoped EC2 SSH and HTTP ingress and RDS MySQL ingress to the administrator's current public IPv4 address (/32).
- Enabled Docker on boot and configured a container restart policy to recover the application after an instance restart.
- Used TLS with CA and hostname verification in HeidiSQL rather than relying on unverified encryption.
- Used CloudShell's session credentials for S3 administration rather than creating long-lived AWS access keys for the local server.
- Used `aws s3 sync --dryrun` before transferring the website files.
- Kept public ACL protections enabled and granted only `s3:GetObject` through the website bucket policy.
- Preserved the upstream website template's license when deploying its files.
- Used a common project tag for resource organization.

## Troubleshooting highlights

| Issue | Investigation and resolution |
| --- | --- |
| Original Git repository prompted for credentials | Cancelled the prompt and used an accessible public alternative permitted by the instructor. The exact cause of the original repository's unavailability was not established. |
| S3 object count was zero after a successful dry run | Recognized that dry run does not upload objects; ran the actual synchronization and checked the five resulting objects. |
| Account-level S3 Block Public Access query returned `NoSuchPublicAccessBlockConfiguration` | Confirmed no explicit configuration was returned, changed only bucket-level policy restrictions and validated the resulting public access. |
| EC2 public IP changed after stop/start | Rechecked the connection endpoint and validated the Docker application again. |

## Repository structure

```text
.
├── README.md
├── docs/
│   ├── implementation.md
│   └── security-and-costs.md
├── scripts/
│   ├── deploy-s3.sh
│   └── sample-db.sql
├── config/
│   └── s3-public-read-policy.example.json
├── evidence/
│   └── README.md
└── .gitignore
```

- [Implementation notes](docs/implementation.md): commands and service configuration.
- [Security and cost considerations](docs/security-and-costs.md): lab trade-offs and operational cleanup.
- [Deployment script](scripts/deploy-s3.sh): reusable, dry-run-first S3 upload helper, added during portfolio documentation.
- [Evidence checklist](evidence/README.md): screenshots to add after redaction.

## Production considerations and next iterations

This is an educational lab. The current S3 website uses public read access and HTTP. RDS is publicly addressable but restricted by a security group. A production implementation would use a private S3 REST origin with CloudFront Origin Access Control and HTTPS, private database subnets, stronger access controls and monitoring.

Planned improvements (not implemented in this version):

- [ ] Recreate the infrastructure with Terraform.
- [ ] Automate deployment through GitHub Actions using AWS OIDC and a scoped IAM role.
- [ ] Add HTTPS with CloudFront and a private S3 origin.
- [ ] Add CloudWatch monitoring, alarms and cost controls.

## Credits and references

- Academic context: UNIR public-cloud foundational services laboratory.
- Tetris container: `santospardos/unir:tetris01`, used as a third-party demonstration image.
- Website template: [Start Bootstrap – Scrolling Nav](https://github.com/StartBootstrap/startbootstrap-scrolling-nav), MIT license. The original website source is not included in this documentation repository.
- [AWS S3 static website tutorial](https://docs.aws.amazon.com/AmazonS3/latest/userguide/HostingWebsiteOnS3Setup.html)
- [AWS S3 access management](https://docs.aws.amazon.com/AmazonS3/latest/userguide/access-management.html)

> Resource identifiers, IP addresses, credentials and account details are intentionally omitted from the public documentation. The screenshots are to be supplied and redacted by the project owner.
