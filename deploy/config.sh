# Shared settings for the local deployment scripts (sourced, not executed).
# Override any value with an environment variable of the same name.

: "${AWS_PROFILE:=hayaitech}"
: "${AWS_DEFAULT_REGION:=ap-northeast-1}"
export AWS_PROFILE AWS_DEFAULT_REGION

: "${APP_DOMAIN:=freelanceflow.hayaix.tech}"
: "${HOSTED_ZONE_NAME:=hayaix.tech}"

# Since 2026-11-29 the app runs on the shared Lightsail host hayaix-tokyo, next to other sites. That
# host's own Caddy terminates TLS and proxies to the app (see docs/deployment/AWS_LIGHTSAIL.md).
# SHARED_HOST=1 makes deploy.sh refuse --setup and provision.sh refuse to run, because both would
# change a host that other apps depend on. For a dedicated instance, set SHARED_HOST=0 together with
# its own INSTANCE_NAME, STATIC_IP_NAME, KEY_PAIR_NAME, BUNDLE_ID, AVAILABILITY_ZONE and SSH_KEY.
: "${SHARED_HOST:=1}"
: "${INSTANCE_NAME:=hayaix-tokyo}"
: "${STATIC_IP_NAME:=hayaix-prod-ip}"
: "${KEY_PAIR_NAME:=hayaix-deploy}"
: "${BUNDLE_ID:=large_3_0}"          # shared host: 2 vCPU, 8 GB RAM, 160 GB SSD
: "${BLUEPRINT_ID:=ubuntu_24_04}"
: "${AVAILABILITY_ZONE:=ap-northeast-1a}"

: "${SSH_KEY:=$HOME/.ssh/hayaix_lightsail}"
: "${SSH_USER:=ubuntu}"
: "${REMOTE_DIR:=/opt/freelanceflow}"

ssh_opts=(-i "$SSH_KEY" -o StrictHostKeyChecking=accept-new -o ServerAliveInterval=30)

# Address used for SSH: the static IP (works before DNS propagates).
deploy_host() {
  if [[ -n "${DEPLOY_HOST:-}" ]]; then echo "$DEPLOY_HOST"; return; fi
  aws lightsail get-static-ip --static-ip-name "$STATIC_IP_NAME" --query 'staticIp.ipAddress' --output text
}
