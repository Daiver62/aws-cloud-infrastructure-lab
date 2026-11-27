#!/usr/bin/env bash
# Portfolio addition: upload public website files to an existing bucket.
# Default is a dry run. Does not configure permissions or delete remote objects.
set -euo pipefail
if [[ $# -lt 2 || $# -gt 3 ]]; then
  echo 'Usage: deploy-s3.sh SITE_DIR BUCKET [--apply]' >&2
  exit 2
fi
site_dir=$1
bucket=$2
mode=${3:---dryrun}
[[ -f "$site_dir/index.html" ]] || { echo 'Missing index.html' >&2; exit 2; }
[[ "$bucket" =~ ^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$ ]] || { echo 'Use a plain bucket name' >&2; exit 2; }
# Restrict the upload to the five known lab files. No unrelated files or secrets.
args=(s3 sync "$site_dir/" "s3://$bucket/" --no-follow-symlinks --exclude '*' --include 'index.html' --include 'LICENSE' --include 'css/styles.css' --include 'js/scripts.js' --include 'assets/favicon.ico')
case "$mode" in
  --dryrun) aws "${args[@]}" --dryrun ;;
  --apply) aws "${args[@]}" ;;
  *) echo 'Use --apply or omit the third argument for dry run' >&2; exit 2 ;;
esac
