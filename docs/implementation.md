# Implementation notes

These notes describe the completed lab and selected commands. They are not an automated end-to-end provisioning guide. Replace placeholders with your own values and use authorized AWS access. All AWS resources were deployed in us-east-2 (Ohio).

## 1. EC2 and Docker

Configuration: Amazon Linux 2023 (x86_64), t3.micro, 8 GiB encrypted gp3 root volume, standard CPU credits. The security group allowed inbound TCP 22 and 80 only from the administrator's public IPv4 /32. SSH used a private key kept outside the repository.

Representative commands run on EC2:

```bash
sudo dnf install -y docker
sudo systemctl enable --now docker
sudo docker pull santospardos/unir:tetris01
sudo docker run -d --name unir-tetris --restart unless-stopped -p 80:80 santospardos/unir:tetris01
sudo docker ps
curl -I http://localhost/
```

Validation: Docker was running, the container exposed HTTP on port 80, and the application rendered in a browser. Stop/start behavior was also tested; a public IP change required updating the connection endpoint.

## 2. RDS and MySQL

Configuration: MySQL Community 8.4.11, db.t4g.micro, Single-AZ, 20 GiB gp2, AWS-managed encryption key, automated backup retention of one day. The database was publicly accessible for direct HeidiSQL testing, with TCP 3306 restricted to the administrator's public IPv4 /32.

HeidiSQL used the RDS endpoint, the AWS trust bundle and CA/hostname verification. Credentials were not committed.

```sql
SHOW SESSION STATUS LIKE 'Ssl_cipher';
```

Observed cipher: `ECDHE-RSA-AES256-GCM-SHA384`. A sample schema and three records were created, then retrieved in a query. A reconstructed equivalent sample is in [sample-db.sql](../scripts/sample-db.sql); the sample descriptions are illustrative, not a transcript.

AWS CA bundle: https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem

## 3. S3 static website

Configuration: general purpose bucket, global namespace, Bucket owner enforced, versioning disabled, Object Lock disabled and SSE-S3 encryption. Initially all four public access blocks were enabled. A project tag was added as part of the lab configuration plan.

### Prepare the deployment on Debian

```bash
git clone --depth 1 https://github.com/StartBootstrap/startbootstrap-scrolling-nav.git
mkdir -p s3-site
cp -a startbootstrap-scrolling-nav/dist/. s3-site/
cp startbootstrap-scrolling-nav/LICENSE s3-site/
tar -czvf s3-site.tar.gz -C s3-site .
tar -tzf s3-site.tar.gz
```

The archive was transferred to Windows via SCP and then uploaded through CloudShell's file-upload interface. The original deployment used five files: `index.html`, `LICENSE`, `assets/favicon.ico`, `css/styles.css`, `js/scripts.js`.

### Deploy and validate

In CloudShell, using an existing bucket in the lab account:

```bash
export BUCKET='replace-with-your-dedicated-bucket-name'
mkdir -p "$HOME/s3-site"
tar -xzvf "$HOME/s3-site.tar.gz" -C "$HOME/s3-site"
aws s3 sync "$HOME/s3-site/" "s3://$BUCKET/" --dryrun
aws s3 sync "$HOME/s3-site/" "s3://$BUCKET/"
aws s3 ls "s3://$BUCKET/" --recursive --human-readable --summarize
aws s3 website "s3://$BUCKET/" --index-document index.html
aws s3api get-bucket-website --bucket "$BUCKET"
```

Observed deployment: five objects, 261.1 KiB. The website index was `index.html`.

### Public website access (lab only)

Consult account- and bucket-level Block Public Access before making changes. Do not weaken account-wide or organization-wide controls to reproduce this example. The lab retained both ACL-related protections and allowed public policies on this one bucket. It used a policy granting only `s3:GetObject` to anonymous visitors. See [policy template](../config/s3-public-read-policy.example.json). The template placeholder must be replaced with your own dedicated website bucket name before use.

The policy applies to every current and future object in the bucket. Never store confidential files there. The website endpoint uses HTTP, not HTTPS.

Validation commands for the Ohio region:

```bash
aws s3api get-bucket-policy-status --bucket "$BUCKET"
curl -I "http://$BUCKET.s3-website.us-east-2.amazonaws.com/"
```

Observed policy status: `IsPublic: true`. Observed HTTP response: `200 OK`, `Server: AmazonS3`, `Content-Length: 4748`. The website was opened in Chrome and CSS rendered correctly. No full browser automation or load testing was performed.
