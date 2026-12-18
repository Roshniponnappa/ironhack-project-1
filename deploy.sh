#!/usr/bin/env bash
# deploy.sh: deploys the voting app on the three servers. Run it from the root of the repository after terraform apply.
#
# What a good deploy script does:
#   - strict mode (set -euo pipefail)
#   - the addresses come from `terraform output`, never typed by hand
#   - the order is: the data machine first, then the worker, then the web machine
#   - a health check after each tier, and a non-zero exit if anything fails
#   - idempotent: running it twice breaks nothing
#
# The application's code is in this repository (vote/, worker/, result/), and every server must run the same code.




set -euo pipefail

# Move to the project root directory
cd "$(dirname "$0")"

# Get server IP addresses from Terraform
DATA_IP=$(terraform -chdir=terraform output -raw data_private_ip)
WORKER_IP=$(terraform -chdir=terraform output -raw worker_private_ip)
WEB_IP=$(terraform -chdir=terraform output -raw web_public_ip)

# Locate the SSH private key
SSH_KEY="$PWD/votingapp.pem"

# SSH connection settings
SSH_OPTS=(
  -i "$SSH_KEY"
  -o StrictHostKeyChecking=accept-new
  -o BatchMode=yes
  -o ConnectTimeout=10
)

# Display the server addresses
echo "Voting App Deployment"
echo "---------------------"
echo "Data Server:   $DATA_IP"
echo "Worker Server: $WORKER_IP"
echo "Web Server:    $WEB_IP"


# Connect directly to the Web Server
ssh_web() {
  ssh "${SSH_OPTS[@]}" "ubuntu@$WEB_IP" "$@"
}

# Connect to private servers through the Web Server
ssh_private() {
  local target_ip="$1"
  shift

  ssh "${SSH_OPTS[@]}" \
    -J "ubuntu@$WEB_IP" \
    "ubuntu@$target_ip" "$@"
}

# Test SSH connectivity
echo ""
echo "Testing server connections..."

echo "Web Server:"
ssh_web "hostname"

echo "Worker Server:"
ssh_private "$WORKER_IP" "hostname"

echo "Data Server:"
ssh_private "$DATA_IP" "hostname"

echo "All SSH connections successful!"

# Check Data Server health
echo ""
echo "Checking Data Server..."

ssh_private "$DATA_IP" '
  systemctl is-active --quiet redis-server
  systemctl is-active --quiet postgresql
  redis-cli ping | grep -q PONG
  pg_isready -q
'

echo "Data Server: Redis and PostgreSQL are healthy!"

# Deploy Worker application
echo ""
echo "Deploying Worker application..."

# Copy Worker source files to the Worker Server
rsync -av \
  --exclude='Dockerfile' \
  --exclude='.dockerignore' \
  -e "ssh -i $SSH_KEY -o StrictHostKeyChecking=accept-new -o BatchMode=yes -o ConnectTimeout=10 -J ubuntu@$WEB_IP" \
  worker/ "ubuntu@$WORKER_IP:/home/ubuntu/worker-deploy/"

# Install, build and restart the Worker
ssh_private "$WORKER_IP" '
  sudo -n rsync -a --delete /home/ubuntu/worker-deploy/ /opt/votingapp/worker/
  sudo -n dotnet restore /opt/votingapp/worker/Worker.csproj
  sudo -n dotnet build /opt/votingapp/worker/Worker.csproj -c Release --no-restore
  sudo -n chown -R worker:worker /opt/votingapp/worker
  sudo -n systemctl restart worker
  sudo -n systemctl is-active --quiet worker
'

echo "Worker deployment successful!"

# Deploy Vote application
echo ""
echo "Deploying Vote application..."

# Copy Vote source files to the Web Server
rsync -av \
  --exclude='Dockerfile' \
  --exclude='.dockerignore' \
  --exclude='.venv' \
  --exclude='__pycache__' \
  -e "ssh -i $SSH_KEY -o StrictHostKeyChecking=accept-new -o BatchMode=yes -o ConnectTimeout=10" \
  vote/ "ubuntu@$WEB_IP:/home/ubuntu/vote-deploy/"

# Install files, dependencies and restart Vote
ssh_web '
  sudo -n rsync -a --delete \
    --exclude=".venv/" \
    --exclude="__pycache__/" \
    /home/ubuntu/vote-deploy/ /opt/votingapp/vote/

  sudo -n chown -R vote:vote /opt/votingapp/vote

  sudo -n -u vote env HOME=/tmp \
    /opt/votingapp/vote/.venv/bin/pip install \
    -r /opt/votingapp/vote/requirements.txt

    sudo -n systemctl restart vote
  sudo -n systemctl is-active --quiet vote

  for attempt in {1..10}; do
    if curl -fsS http://localhost/ > /dev/null 2>&1; then
      break
    fi

    if [ "$attempt" -eq 10 ]; then
      echo "Vote application health check failed!"
      exit 1
    fi

    sleep 3
  done
'

echo "Vote deployment successful!"

  
# Deploy Result application
echo ""
echo "Deploying Result application..."

# Copy Result source files to the Web Server
rsync -av \
  --exclude='Dockerfile' \
  --exclude='.dockerignore' \
  --exclude='node_modules' \
  -e "ssh -i $SSH_KEY -o StrictHostKeyChecking=accept-new -o BatchMode=yes -o ConnectTimeout=10" \
  result/ "ubuntu@$WEB_IP:/home/ubuntu/result-deploy/"

# Install files, restart and verify Result
ssh_web '
  sudo -n rsync -a --delete \
    --exclude="node_modules/" \
    /home/ubuntu/result-deploy/ /opt/votingapp/result/

  sudo -n chown -R result:result /opt/votingapp/result

  sudo -n systemctl restart result
  sudo -n systemctl is-active --quiet result

  for attempt in {1..10}; do
    if curl -fsS http://localhost:8080/ > /dev/null 2>&1; then
      break
    fi

    if [ "$attempt" -eq 10 ]; then
      echo "Result application health check failed!"
      exit 1
    fi

    sleep 3
  done
'

echo "Result deployment successful!"
