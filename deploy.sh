#!/bin/bash
set -e

MAIN="simran-devops.duckdns.org"
API="api-simran-devops.duckdns.org"
ADMIN="admin-simran-devops.duckdns.org"

echo "==============================="
echo "   AUTO DEPLOYMENT STARTED"
echo "==============================="

echo "[1] Updating server..."
sudo apt update -y

echo "[2] Installing nginx + postgresql..."
sudo apt install -y nginx postgresql postgresql-contrib

sudo systemctl enable nginx
sudo systemctl enable postgresql
sudo systemctl restart nginx
sudo systemctl restart postgresql

echo "[3] Creating website directories..."
sudo mkdir -p /var/www/main
sudo mkdir -p /var/www/api
sudo mkdir -p /var/www/admin

echo "[4] Creating default pages..."
sudo bash -c "cat > /var/www/main/index.html" <<EOF
<html>
<head><title>MAIN DOMAIN</title></head>
<body style="font-family: Arial;">
<h1> MAIN DOMAIN DEPLOYED SUCCESSFULLY</h1>
<p><b>Domain:</b> $MAIN</p>

<h2>Available Services</h2>
<ul>
  <li><a href="http://$API">API Service</a></li>
  <li><a href="http://$ADMIN">Admin Panel</a></li>
</ul>

<p> This entire setup was deployed automatically using a single script.</p>
</body>
</html>
EOF

sudo bash -c "cat > /var/www/api/index.html" <<EOF
<html>
<head><title>API SERVICE</title></head>
<body style="font-family: Arial;">
<h1>⚙️ API SUBDOMAIN WORKING</h1>
<p><b>Domain:</b> $API</p>

<p>This is the API service landing page.</p>

<a href="http://$MAIN">⬅ Back to Main</a>
</body>
</html>
EOF

sudo bash -c "cat > /var/www/admin/index.html" <<EOF
<html>
<head><title>ADMIN PANEL</title></head>
<body style="font-family: Arial;">
<h1> ADMIN SUBDOMAIN WORKING</h1>
<p><b>Domain:</b> $ADMIN</p>

<p>This is the Admin Panel landing page.</p>

<a href="http://$MAIN">⬅ Back to Main</a>
</body>
</html>
EOF

echo "[5] Configuring nginx virtual hosts..."
sudo bash -c "cat > /etc/nginx/sites-available/main" <<EOF
server {
    listen 80;
    server_name $MAIN;
    root /var/www/main;
    index index.html;
}
EOF

sudo bash -c "cat > /etc/nginx/sites-available/api" <<EOF
server {
    listen 80;
    server_name $API;
    root /var/www/api;
    index index.html;
}
EOF

sudo bash -c "cat > /etc/nginx/sites-available/admin" <<EOF
server {
    listen 80;
    server_name $ADMIN;
    root /var/www/admin;
    index index.html;
}
EOF

echo "[6] Enabling nginx configs..."
sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -sf /etc/nginx/sites-available/main /etc/nginx/sites-enabled/
sudo ln -sf /etc/nginx/sites-available/api /etc/nginx/sites-enabled/
sudo ln -sf /etc/nginx/sites-available/admin /etc/nginx/sites-enabled/

sudo nginx -t
sudo systemctl restart nginx

echo "[7] Running PostgreSQL automation script..."
sudo -u postgres psql -f /home/whizcamp/auto-deploy/init.sql

echo "==============================="
echo "   DEPLOYMENT COMPLETED ✅"
echo "==============================="
echo "Main:  http://$MAIN"
echo "API:   http://$API"
echo "Admin: http://$ADMIN"
echo "DB: devopsdb created + table deployment_logs created"
