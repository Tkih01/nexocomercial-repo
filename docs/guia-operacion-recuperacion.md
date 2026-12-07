# Guía de Operación y Recuperación — NexoComercial

## 1. Monitoreo y diagnóstico diario
```bash
# Estado general de servicios críticos
systemctl status ssh smbd cups mariadb apache2 docker --no-pager

# Puertos en escucha y reglas de firewall
ss -tulnp
ufw status numbered

# Registros recientes
journalctl -u smbd -n 20 --no-pager
tail -n 20 /var/log/apache2/intranet_error.log
docker logs --tail 20 nexo-web
```

## 2. Política de respaldos (RPO / RTO)
- **Frecuencia:** diaria a las 02:00 AM vía `cron`.
- **Retención:** 7 días en `/var/backups/nexo/`.
- **RPO:** 24 horas | **RTO:** 30 minutos.
- **Integridad:** validación mediante `sha256sum -c checksums.sha256`.

## 3. Procedimiento de recuperación paso a paso
```bash
# 1. Identificar el respaldo más reciente
ULTIMO=$(ls -td /var/backups/nexo/*/ | head -1)

# 2. Verificar integridad antes de restaurar
(cd "$ULTIMO" && sha256sum -c checksums.sha256)

# 3. Restaurar directorios compartidos (/srv/nexo)
sudo tar -xzf "${ULTIMO}srv_nexo.tar.gz" -C /

# 4. Restaurar base de datos MariaDB
sudo mysql nexocomercial < "${ULTIMO}nexocomercial.sql"
```
