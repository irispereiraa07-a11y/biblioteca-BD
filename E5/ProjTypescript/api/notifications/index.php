<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=utf-8");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") { http_response_code(204); exit; }
if ($_SERVER["REQUEST_METHOD"] !== "GET") { http_response_code(405); echo json_encode(["error"=>"Method not allowed"]); exit; }

$dsn  = "pgsql:host=172.18.169.14;port=5432;dbname=bd048";
$user = getenv('DB_USER');
$pass = getenv('DB_PASS');

function timeAgo(?string $ts): string {
  if (!$ts) return "";
  $t = strtotime($ts);
  if ($t === false) return "";

  $diff = time() - $t;
  if ($diff < 0) $diff = 0;

  if ($diff < 60) return "Há " . $diff . " seg";
  $mins = intdiv($diff, 60);
  if ($mins < 60) return "Há " . $mins . " min";
  $hours = intdiv($mins, 60);
  if ($hours < 24) return "Há " . $hours . " horas";
  $days = intdiv($hours, 24);
  return "Há " . $days . " dia" . ($days === 1 ? "" : "s");
}

try {
  $pdo = new PDO($dsn, $user, $pass, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
  ]);
  
  $sql = "
    SELECT
      rsv.id_reserva AS id,

      CASE
        WHEN rsv.data_levantamento IS NOT NULL THEN
          'Livro \"' || rec.titulo || '\" levantado por ' ||
          (u.primeiro_nome || ' ' || u.ultimo_nome) || '.'
        WHEN rsv.data_limite_levantamento IS NOT NULL
             AND rsv.data_levantamento IS NULL
             AND rsv.data_limite_levantamento < CURRENT_DATE THEN
          'Reserva expirada para \"' || rec.titulo || '\".'
        ELSE
          'Reserva criada para \"' || rec.titulo || '\" por ' ||
          (u.primeiro_nome || ' ' || u.ultimo_nome) || '.'
      END AS message,

      CASE
        WHEN rsv.data_levantamento IS NOT NULL THEN 'success'
        WHEN rsv.data_limite_levantamento IS NOT NULL
             AND rsv.data_levantamento IS NULL
             AND rsv.data_limite_levantamento < CURRENT_DATE THEN 'warning'
        ELSE 'info'
      END AS type,

      CASE
        WHEN rsv.data_levantamento IS NOT NULL THEN rsv.data_levantamento::timestamp
        WHEN rsv.data_limite_levantamento IS NOT NULL
             AND rsv.data_levantamento IS NULL
             AND rsv.data_limite_levantamento < CURRENT_DATE THEN (rsv.data_limite_levantamento::timestamp)
        ELSE rsv.data_reserva::timestamp
      END AS event_ts

    FROM bd048_schema.reserva rsv
    JOIN bd048_schema.utilizador u ON u.id_utilizador = rsv.id_utilizador
    JOIN bd048_schema.recurso rec  ON rec.id_recurso  = rsv.id_recurso

    ORDER BY event_ts DESC
    LIMIT 20
  ";

  $stmt = $pdo->query($sql);
  $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

  $out = array_map(function ($r) {
    return [
      "id" => "n" . $r["id"],
      "message" => $r["message"],
      "type" => $r["type"],
      "timestamp" => timeAgo($r["event_ts"]),
    ];
  }, $rows);

  echo json_encode($out, JSON_UNESCAPED_UNICODE);

} catch (Throwable $e) {
  http_response_code(500);
  echo json_encode(["error" => "Database error", "details" => $e->getMessage()]);
}
