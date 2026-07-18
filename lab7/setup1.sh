#!/bin/bash
sudo dnf install -y httpd
sudo systemctl enable --now httpd
echo "<h1>Hello from Public Instance</h1>" | sudo tee /var/www/html/index.html 