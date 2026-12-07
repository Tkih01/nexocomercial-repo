# Guía de Despliegue — NexoComercial

## 1. Requisitos previos
- VirtualBox con VM `SRV-FINAL` (Ubuntu Server LTS 64-bit, 2 GB RAM, 25 GB disco).
- Red: Adaptador 1 en **NAT** (`enp0s3`) y Adaptador 2 en **Adaptador Puente** (`enp0s8`, IP `192.168.100.191`).

## 2. Configuración base del sistema
```bash
sudo timedatectl set-timezone America/Mexico_City
sudo apt update && sudo apt upgrade -y
sudo apt install -y openssh-server net-tools curl git htop tree ufw
sudo systemctl enable --now ssh
```

## 3. Usuarios, grupos y directorios (mínimo privilegio)
```bash
sudo groupadd ventas && sudo groupadd contabilidad && sudo groupadd ti
sudo useradd -m -s /bin/bash -G ventas ana_ventas
sudo useradd -m -s /bin/bash -G contabilidad carlos_conta
sudo useradd -m -s /bin/bash -G ti soporte_ti
sudo mkdir -p /srv/nexo/{publico,ventas,contabilidad,ti}
sudo chown root:ventas /srv/nexo/ventas
sudo chown root:contabilidad /srv/nexo/contabilidad
sudo chown root:ti /srv/nexo/ti /srv/nexo/publico
sudo chmod 2770 /srv/nexo/ventas /srv/nexo/contabilidad /srv/nexo/ti
sudo chmod 2775 /srv/nexo/publico
```

## 4. Samba y CUPS
```bash
sudo apt install -y samba cups printer-driver-cups-pdf
# Configurar /etc/samba/smb.conf usando samba/smb.conf.example
sudo smbpasswd -a ana_ventas
sudo smbpasswd -a carlos_conta
sudo testparm -s && sudo systemctl enable --now smbd nmbd
sudo systemctl enable --now cups
sudo cupsctl --remote-admin --remote-any --share-printers
```

## 5. MariaDB y Apache (HTTP + HTTPS)
```bash
sudo apt install -y mariadb-server apache2 php libapache2-mod-php php-mysql openssl
sudo systemctl enable --now mariadb
# Importar sql/schema.sql y crear usuarios nexo_app y nexo_lector con contraseñas seguras
# Copiar web/ a /var/www/, apache/*.conf a /etc/apache2/sites-available/
# Generar certificado SSL autofirmado en /etc/ssl/certs/intranet-nexo.crt y /etc/ssl/private/intranet-nexo.key
sudo a2enmod ssl && sudo a2dissite 000-default.conf
sudo a2ensite nexocomercial.conf intranet.conf
sudo apache2ctl configtest && sudo systemctl reload apache2
```

## 6. Firewall UFW y Respaldos
```bash
sudo ufw default deny incoming && sudo ufw default allow outgoing
for p in 22 80 443 445 631 8080; do sudo ufw allow ${p}/tcp; done
sudo ufw --force enable
sudo install -m 700 scripts/backup_nexo.sh /usr/local/bin/backup_nexo.sh
(crontab -l 2>/dev/null; echo "0 2 * * * /usr/local/bin/backup_nexo.sh >> /var/log/backup_nexo.log 2>&1") | crontab -
```

## 7. Contenedor Docker
```bash
sudo apt install -y docker.io && sudo systemctl enable --now docker
cd docker
sudo docker build -t nexo-portal:1.0 .
sudo docker network create nexo_net
sudo docker volume create nexo_web_data
sudo docker run -d --name nexo-web --network nexo_net -p 8080:80   -v nexo_web_data:/usr/share/nginx/html --restart unless-stopped nexo-portal:1.0
```
