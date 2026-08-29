<?php
declare(strict_types=1);

header("Access-Control-Allow-Origin: *");
header("Vary: Origin");
header("Access-Control-Allow-Methods: GET, POST, PATCH, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Access-Control-Max-Age: 86400");
header("Content-Type: application/json; charset=utf-8");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
  http_response_code(204);
  exit;
}

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
  http_response_code(405);
  echo json_encode(["error" => "Method not allowed"]);
  exit;
}

/* =========================
   DB connection
   ========================= */
$dsn  = "pgsql:host=172.18.169.14;port=5432;dbname=bd048";
$user = getenv('DB_USER');
$pass = getenv('DB_PASS'); 

try {
  $pdo = new PDO($dsn, $user, $pass, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
  ]);

  $sql = "
    SELECT
      r.id_recurso            AS id,
      r.titulo                AS title,
      CONCAT(a.primeiro_nome_autor, ' ', a.ultimo_nome_autor) AS author,
      l.isbn                  AS isbn,
      c.nome_categoria        AS category,
      r.disponibilidade       AS status,
      l.localizacao           AS location,
      r.ano_publicacao        AS year
    FROM bd048_schema.recurso r
    JOIN bd048_schema.livro l     ON l.id_recurso = r.id_recurso
    LEFT JOIN bd048_schema.autor a    ON a.id_autor = r.id_autor
    LEFT JOIN bd048_schema.categoria c ON c.id_categoria = r.id_categoria
    ORDER BY r.titulo
  ";

  $stmt = $pdo->query($sql);
  $books = $stmt->fetchAll(PDO::FETCH_ASSOC);

  echo json_encode($books, JSON_UNESCAPED_UNICODE);

} catch (Throwable $e) {
  http_response_code(500);
  echo json_encode([
    "error" => "Database error",
    "details" => $e->getMessage()
  ]);
}