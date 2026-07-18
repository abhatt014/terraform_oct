#!/bin/bash
sudo dnf install -y httpd
sudo systemctl enable --now httpd
echo "<h1>Hello from Private Instance</h1>" | sudo tee /var/www/html/index.html 