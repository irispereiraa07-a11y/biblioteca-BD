<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=utf-8");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
  http_response_code(204);
  exit;
}

$dsn  = "pgsql:host=172.18.169.14;port=5432;dbname=bd048";
$user = getenv('DB_USER');
$pass = getenv('DB_PASS');

try {
  $pdo = new PDO($dsn, $user, $pass, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
  ]);

  $sql = "
	  SELECT
		u.id_utilizador AS id,
		CONCAT(u.primeiro_nome, ' ', u.ultimo_nome) AS name,
		u.email AS email,

		CASE
		  WHEN a.id_utilizador IS NOT NULL THEN 'STUDENT'
		  WHEN p.id_utilizador IS NOT NULL THEN 'TEACHER'
		  WHEN f.id_utilizador IS NOT NULL THEN 'ADMIN'
		  ELSE 'STUDENT'
		END AS role,

		COALESCE(SUM(m.valor), 0) AS fines

	  FROM bd048_schema.utilizador u
	  LEFT JOIN bd048_schema.aluno a       ON a.id_utilizador = u.id_utilizador
	  LEFT JOIN bd048_schema.professor p   ON p.id_utilizador = u.id_utilizador
	  LEFT JOIN bd048_schema.funcionario f ON f.id_utilizador = u.id_utilizador

	  LEFT JOIN bd048_schema.emprestimo e  ON e.id_utilizador = u.id_utilizador
	  LEFT JOIN bd048_schema.multa m       ON m.id_emprestimo = e.id_emprestimo

	  GROUP BY u.id_utilizador, a.id_utilizador, p.id_utilizador, f.id_utilizador
	  ORDER BY name
	";

  $stmt = $pdo->query($sql);
  echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC), JSON_UNESCAPED_UNICODE);

} catch (Throwable $e) {
  http_response_code(500);
  echo json_encode([
    "error" => "Database error",
    "details" => $e->getMessage()
  ]);
}
