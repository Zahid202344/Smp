# Smp: Pterodactyl Panel on Render

A ready-to-deploy Docker setup that runs the **Pterodactyl Game Server Panel** on Ubuntu 24.04, designed to run on Render's free tier.

Created and deployed by **Zahid** ([@Zahid202344](https://github.com/Zahid202344)), built for my own SMP and game server projects.

## What this project does

- Runs the Pterodactyl Panel inside a single Docker container
- Bundles everything it needs: Nginx, PHP 8.3, MariaDB and Redis
- Creates the database and the admin account automatically on startup
- Tuned for low memory (MariaDB, Redis and PHP-FPM limits)
- Keeps the service awake with a built-in self-ping

## Tech stack

Ubuntu 24.04, Nginx, PHP 8.3 (FPM), MariaDB, Redis, Pterodactyl Panel, Docker, Render

## Files

- `Dockerfile`: builds the image and installs the panel
- `nginx.conf`: web server configuration (port 10000)
- `start.sh`: starts all services and sets up the admin account

## How to deploy on Render

1. Create a new Web Service from this repository
2. Choose a region and the Free instance type
3. Add these environment variables:
   - `ADMIN_EMAIL`: the admin login email
   - `ADMIN_PASSWORD`: a strong admin password
4. Deploy, then open the Render URL and log in with the email and password you set

## Limitations

- The free tier has 512 MB RAM, so the panel can run slowly or restart
- Data is not persistent: a restart resets the database
- This setup runs the Panel only. Game servers need Wings running on a separate VPS

## Credits

- Setup, configuration and deployment: **Zahid** ([@Zahid202344](https://github.com/Zahid202344))
- [Pterodactyl](https://pterodactyl.io) is an open-source project by its respective authors
