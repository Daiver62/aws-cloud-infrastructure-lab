# Validation evidence

Observed results from the AWS lab on November 27, 2026. Screenshots are cropped originals, not simulated outputs. Browser address bars and unrelated desktop/UI content have been excluded; the EC2 terminal uses a session-local generic prompt. The S3 CLI log is a selected transcript, not a screenshot; its bucket name and request identifiers have been redacted. These are historical results, not a guarantee of current service availability.

| Service | Evidence | What it validates |
| --- | --- | --- |
| EC2 | [Docker validation](ec2-docker.png) | Docker enabled and active; Tetris container running; port 80 mapped; localhost HTTP 200 after instance restart. |
| EC2 | [Tetris in browser](ec2-tetris.png) | Third-party demo application rendered in the browser. |
| RDS | [TLS verification](rds-tls.png) | MySQL session negotiated ECDHE-RSA-AES256-GCM-SHA384. |
| RDS | [SQL query](rds-query.png) | Three sample rows returned by the database. |
| S3 | [CLI deployment transcript](s3-deployment.txt) | Five uploaded objects, 261.1 KiB, website configuration, public policy status and HTTP 200. |
| S3 | [Website in browser](s3-website.png) | Static Bootstrap template rendered with styles. |

## EC2 — Docker validation

![Docker service, running container and HTTP response](ec2-docker.png)

## RDS — SQL and TLS

![MySQL query result](rds-query.png)

![MySQL TLS cipher](rds-tls.png)

## S3 — Static website

![Rendered Start Bootstrap website](s3-website.png)

See the [deployment transcript](s3-deployment.txt) for command-level verification.

## Attribution

Tetris and Start Bootstrap Scrolling Nav are third-party demonstration applications, not original application development by the project owner. See the main [README](../README.md) for credits and project context.
