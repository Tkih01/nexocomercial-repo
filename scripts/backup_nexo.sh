#!/bin/bash
set -e
FECHA=$(date +%Y%m%d_%H%M%S)
DEST="/var/backups/nexo/$FECHA"
mkdir -p "$DEST"

# 1. Respaldo de archivos departamentales (Samba)
tar -czf "$DEST/srv_nexo.tar.gz" -C / srv/nexo

# 2. Respaldo lógico de la base de datos MariaDB
mysqldump nexocomercial > "$DEST/nexocomercial.sql"

# 3. Generación de hashes SHA-256 para comprobar integridad
cd "$DEST" && sha256sum srv_nexo.tar.gz nexocomercial.sql > checksums.sha256

# 4. Retención: eliminar respaldos con más de 7 días
find /var/backups/nexo -mindepth 1 -maxdepth 1 -type d -mtime +7 -exec rm -rf {} +

echo "[$(date)] Respaldo completado en $DEST"
