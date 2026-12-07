# Infraestructura de Servidores — NexoComercial

Proyecto Integrador Final de Administración de Servidores. Implementación completa, segura y reproducible de la infraestructura de **NexoComercial** sobre **Ubuntu Server LTS (VirtualBox)** y **Docker**.

> **Nota de seguridad:** Este repositorio no contiene contraseñas, llaves privadas, certificados ni datos personales reales. Todas las credenciales se gestionan mediante variables de entorno (`.env.example`).

## Arquitectura Lógica

```mermaid
flowchart LR
    Client["Cliente Windows (LAN 192.168.100.0/24)"]
    subgraph VM["SRV-FINAL — Ubuntu Server LTS (192.168.100.191)"]
        UFW["Firewall UFW (Default Deny)"]
        SSH["SSH :22"]
        SMB["Samba :445 (SMB2+ Signing)"]
        CUPS["CUPS :631 (Cola PDF)"]
        APACHE["Apache :80/:443 (VHosts + PHP)"]
        DB["MariaDB :3306 (Solo localhost)"]
        DOCKER["Docker Nginx :8080 (nexo_net + nexo_web_data)"]
        BKP["Cron Backup 02:00 + SHA-256"]
    end

    Client -->|22/445/631/80/443/8080| UFW
    UFW --> SSH
    UFW --> SMB
    UFW --> CUPS
    UFW --> APACHE
    UFW --> DOCKER
    APACHE -->|PDO nexo_app| DB
    BKP -->|tar.gz + mysqldump| SMB
    BKP -->|mysqldump| DB
```

## Inventario de Servicios y Puertos

| Servicio | Puerto / Protocolo | Acceso UFW | Propósito |
| :--- | :---: | :---: | :--- |
| SSH | `22/TCP` | Permitido | Administración remota cifrada |
| Apache HTTP | `80/TCP` | Permitido | Portal institucional (`nexocomercial.local`) y redirección |
| Apache HTTPS | `443/TCP` | Permitido | Intranet cifrada conectada a MariaDB (`intranet.nexocomercial.local`) |
| Samba | `445/TCP` | Permitido | Recursos compartidos departamentales (`Publico`, `Ventas`, `Contabilidad`) |
| CUPS | `631/TCP` | Permitido | Cola de impresión virtual (`cups-pdf`) |
| Docker Nginx | `8080/TCP` | Permitido | Microservicio web contenedorizado con volumen persistente |
| MariaDB | `3306/TCP` | Bloqueado | Acceso restringido a `127.0.0.1` |

## Estructura del Repositorio

```text
nexocomercial-repo/
├── README.md
├── .gitignore
├── .env.example
├── docs/
│   ├── guia-despliegue.md
│   └── guia-operacion-recuperacion.md
├── apache/
│   ├── nexocomercial.conf
│   └── intranet.conf
├── docker/
│   ├── Dockerfile
│   └── index.html
├── samba/
│   └── smb.conf.example
├── scripts/
│   └── backup_nexo.sh
├── sql/
│   └── schema.sql
├── vpn/
│   └── wg0.conf.example
└── web/
    ├── nexocomercial/index.html
    └── intranet/index.php
```

## Cómo subir este repositorio a GitHub

```bash
git init
git add .
git commit -m "feat: infraestructura inicial documentada de NexoComercial"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/nexocomercial-servidores.git
git push -u origin main
```
