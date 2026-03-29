#!/usr/bin/env bash
# Setup GitHub Secrets and Environments for CI/CD
# Usage: bash setup-github-secrets.sh
# Prerequisites: gh CLI installed and authenticated (gh auth login)

set -e

REPO_OWNER="${1:?Usage: $0 <repo-owner> [staging-host] [prod-host]}"
STAGING_HOST="${2:-staging.example.com}"
PROD_HOST="${3:-prod.example.com}"

echo "Setting up GitHub repository secrets..."
echo "Repo owner: $REPO_OWNER"

# Prompt for credentials
read -p "Enter staging SSH host [$STAGING_HOST]: " input && STAGING_HOST="${input:-$STAGING_HOST}"
read -p "Enter staging SSH user [ubuntu]: " STAGING_USER && STAGING_USER="${STAGING_USER:-ubuntu}"
read -p "Enter staging SSH private key path: " STAGING_KEY_PATH
if [ ! -f "$STAGING_KEY_PATH" ]; then
  echo "ERROR: File not found: $STAGING_KEY_PATH"
  exit 1
fi
read -p "Enter staging app directory [/home/ubuntu/sar-app]: " STAGING_APP_DIR && STAGING_APP_DIR="${STAGING_APP_DIR:-/home/ubuntu/sar-app}"

read -p "Enter production SSH host [$PROD_HOST]: " input && PROD_HOST="${input:-$PROD_HOST}"
read -p "Enter production SSH user [ubuntu]: " PROD_USER && PROD_USER="${PROD_USER:-ubuntu}"
read -p "Enter production SSH private key path: " PROD_KEY_PATH
if [ ! -f "$PROD_KEY_PATH" ]; then
  echo "ERROR: File not found: $PROD_KEY_PATH"
  exit 1
fi
read -p "Enter production app directory [/home/ubuntu/sar-app]: " PROD_APP_DIR && PROD_APP_DIR="${PROD_APP_DIR:-/home/ubuntu/sar-app}"

read -p "Enter Slack webhook URL (optional): " SLACK_URL

# Create secrets
echo "Creating GitHub secrets..."
gh secret set STAGING_SSH_HOST --body "$STAGING_HOST" -R "$REPO_OWNER" 2>&1 || echo "Secret already exists"
gh secret set STAGING_SSH_USER --body "$STAGING_USER" -R "$REPO_OWNER" 2>&1 || echo "Secret already exists"
gh secret set STAGING_SSH_PRIVATE_KEY --body "$(cat "$STAGING_KEY_PATH")" -R "$REPO_OWNER" 2>&1 || echo "Secret already exists"
gh secret set STAGING_APP_DIR --body "$STAGING_APP_DIR" -R "$REPO_OWNER" 2>&1 || echo "Secret already exists"

gh secret set PROD_SSH_HOST --body "$PROD_HOST" -R "$REPO_OWNER" 2>&1 || echo "Secret already exists"
gh secret set PROD_SSH_USER --body "$PROD_USER" -R "$REPO_OWNER" 2>&1 || echo "Secret already exists"
gh secret set PROD_SSH_PRIVATE_KEY --body "$(cat "$PROD_KEY_PATH")" -R "$REPO_OWNER" 2>&1 || echo "Secret already exists"
gh secret set PROD_APP_DIR --body "$PROD_APP_DIR" -R "$REPO_OWNER" 2>&1 || echo "Secret already exists"

if [ -n "$SLACK_URL" ]; then
  gh secret set SLACK_WEBHOOK_URL --body "$SLACK_URL" -R "$REPO_OWNER" 2>&1 || echo "Secret already exists"
fi

echo "Creating GitHub environments..."
gh api "repos/$REPO_OWNER/environments" -f name="staging" 2>&1 || echo "Environment already exists"
gh api "repos/$REPO_OWNER/environments" -f name="production" -f deployment_branch_policy='{"protected_branches_only":true}' 2>&1 || echo "Environment already exists"

echo "Setup complete!"
echo "Next steps:"
echo "1. Go to GitHub Settings → Environments → production"
echo "2. Add required reviewers for production approvals"
echo "3. Prepare remote servers (see setup-remote-server.sh)"
