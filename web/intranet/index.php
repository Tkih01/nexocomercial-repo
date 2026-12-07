<?php
$host = getenv('DB_HOST') ?: 'localhost';
$db   = getenv('DB_NAME') ?: 'nexocomercial';
$user = getenv('DB_APP_USER') ?: 'nexo_app';
$pass = getenv('DB_APP_PASS') ?: '';

$pdo = new PDO("mysql:host=$host;dbname=$db;charset=utf8mb4", $user, $pass, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION
]);
$rows = $pdo->query("
    SELECT p.sku, p.nombre, p.stock, p.precio, d.nombre AS depto
    FROM productos p
    JOIN departamentos d ON p.departamento_id = d.id
    ORDER BY p.sku
")->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <title>NexoComercial - Intranet Inventario</title>
  <style>
    body { font-family: Arial, sans-serif; max-width: 820px; margin: 40px auto; color: #1f2937; }
    table { width: 100%; border-collapse: collapse; margin-top: 20px; }
    th, td { border: 1px solid #d1d5db; padding: 10px; text-align: left; }
    th { background: #1d4ed8; color: #fff; }
  </style>
</head>
<body>
  <h1>Intranet NexoComercial — Consulta MariaDB en vivo</h1>
  <p>Conexion exitosa a la base de datos <strong>nexocomercial</strong> mediante el usuario <code>nexo_app</code>.</p>
  <table>
    <tr><th>SKU</th><th>Producto</th><th>Departamento</th><th>Stock</th><th>Precio (MXN)</th></tr>
    <?php foreach ($rows as $r): ?>
      <tr>
        <td><?= htmlspecialchars($r['sku']) ?></td>
        <td><?= htmlspecialchars($r['nombre']) ?></td>
        <td><?= htmlspecialchars($r['depto']) ?></td>
        <td><?= htmlspecialchars($r['stock']) ?></td>
        <td>$<?= number_format($r['precio'], 2) ?></td>
      </tr>
    <?php endforeach; ?>
  </table>
</body>
</html>
