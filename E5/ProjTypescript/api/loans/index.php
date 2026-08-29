<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=utf-8");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") { http_response_code(204); exit; }

$dsn  = "pgsql:host=172.18.169.14;port=5432;dbname=bd048";
$user = getenv('DB_USER');
$pass = getenv('DB_PASS'); 

try {
  $pdo = new PDO($dsn, $user, $pass, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);

  if ($_SERVER["REQUEST_METHOD"] === "GET") {
	  $sql = "
		  SELECT
			e.id_emprestimo AS id,
			e.id_recurso    AS bookId,
			r.titulo        AS bookTitle,
			e.id_utilizador AS userId,
			CONCAT(u.primeiro_nome, ' ', u.ultimo_nome) AS userName,
			e.data_emprestimo::text         AS loanDate,
			e.data_devolucao_efetiva::text  AS dueDate,
			e.data_devolucao_prevista::text AS expectedDueDate,

			CASE
			  WHEN e.data_devolucao_efetiva IS NULL THEN 'Sem data limite definida'
				WHEN e.data_devolucao_prevista < CURRENT_DATE AND e.estado_emprestimo != 'concluído' THEN 'Em atraso'
			  ELSE e.estado_emprestimo
			END AS status

		  FROM bd048_schema.emprestimo e
		  JOIN bd048_schema.recurso r    ON r.id_recurso = e.id_recurso
		  JOIN bd048_schema.utilizador u ON u.id_utilizador = e.id_utilizador
		  ORDER BY e.id_emprestimo DESC
		";

	  $stmt = $pdo->query($sql);
	  echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC), JSON_UNESCAPED_UNICODE);
	  exit;
  }
  
  else if ($_SERVER["REQUEST_METHOD"] === "POST") {
	  $raw = file_get_contents("php://input");
	  $body = json_decode($raw ?? "", true);

	  $bookId = isset($body["bookId"]) ? (int)$body["bookId"] : 0;
	  $userId = isset($body["userId"]) ? (int)$body["userId"] : 0;

	  if ($bookId <= 0 || $userId <= 0) {
		http_response_code(400);
		echo json_encode(["error" => "Missing/invalid bookId or userId"]);
		exit;
	  }

	  $funcionarioId = (int)$pdo->query("
		  SELECT id_utilizador
		  FROM bd048_schema.funcionario
		  WHERE pode_emprestar = TRUE
		  ORDER BY id_utilizador
		  LIMIT 1
	  ")->fetchColumn();

		if ($funcionarioId <= 0) {
		  http_response_code(500);
		  echo json_encode(["error" => "No funcionario with pode_emprestar = TRUE"]);
		  exit;
		}

	  try {
		$pdo->beginTransaction();

		$check = $pdo->prepare("
		  SELECT disponibilidade
		  FROM bd048_schema.recurso
		  WHERE id_recurso = :rid
		  FOR UPDATE
		");
		$check->execute([":rid" => $bookId]);
		$row = $check->fetch(PDO::FETCH_ASSOC);

		if (!$row) {
		  $pdo->rollBack();
		  http_response_code(404);
		  echo json_encode(["error" => "Book not found"]);
		  exit;
		}

		$disp = (string)$row["disponibilidade"];
		if ($disp !== "disponível") {
		  $pdo->rollBack();
		  http_response_code(409);
		  echo json_encode(["error" => "Book is not available", "status" => $disp]);
		  exit;
		}

		$insert = $pdo->prepare("
		  INSERT INTO bd048_schema.emprestimo
			(id_utilizador, id_funcionario, id_recurso, data_emprestimo, data_devolucao_efetiva, data_devolucao_prevista, estado_emprestimo)
		  VALUES
			(:uid, :fid, :rid, CURRENT_DATE, CURRENT_DATE + INTERVAL '31 days', CURRENT_DATE + INTERVAL '14 days', 'em curso')
		  RETURNING id_emprestimo
		");
		$insert->execute([
		  ":uid" => $userId,
		  ":fid" => $funcionarioId,
		  ":rid" => $bookId,
		]);
		$newId = (int)$insert->fetchColumn();

		$upd = $pdo->prepare("
		  UPDATE bd048_schema.recurso
		  SET disponibilidade = 'emprestado'
		  WHERE id_recurso = :rid
		");
		$upd->execute([":rid" => $bookId]);

		$fetch = $pdo->prepare("
		  SELECT
			e.id_emprestimo AS id,
			e.id_recurso    AS bookId,
			r.titulo        AS bookTitle,
			e.id_utilizador AS userId,
			CONCAT(u.primeiro_nome, ' ', u.ultimo_nome) AS userName,
			e.data_emprestimo::text         AS loanDate,
			e.data_devolucao_efetiva::text  AS dueDate,
			e.data_devolucao_prevista::text AS expectedDueDate,
			e.estado_emprestimo             AS status
		  FROM bd048_schema.emprestimo e
		  JOIN bd048_schema.recurso r    ON r.id_recurso = e.id_recurso
		  JOIN bd048_schema.utilizador u ON u.id_utilizador = e.id_utilizador
		  WHERE e.id_emprestimo = :id
		");
		$fetch->execute([":id" => $newId]);
		$loan = $fetch->fetch(PDO::FETCH_ASSOC);

		$pdo->commit();

		echo json_encode($loan ?: ["ok" => true], JSON_UNESCAPED_UNICODE);
		exit;

	  } catch (Throwable $e) {
		if ($pdo->inTransaction()) $pdo->rollBack();
		http_response_code(500);
		echo json_encode(["error" => "Database error", "details" => $e->getMessage()]);
		exit;
	  }
	}
} catch (Throwable $e) {
  http_response_code(500);
  echo json_encode(["error" => "Database error", "details" => $e->getMessage()]);
}
