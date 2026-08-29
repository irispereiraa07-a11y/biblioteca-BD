<?php
declare(strict_types=1);

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=utf-8");

$dsn = "pgsql:host=172.18.169.14;port=5432;dbname=bd048";
$user = "unilib_user";
$pass = "pass1234";

try {
  $pdo = new PDO($dsn, $user, $pass, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
  ]);

  $pdo->exec("SET search_path TO bd048_schema, public");
} catch (Throwable $e) {
  http_response_code(500);
  echo json_encode(["error" => "Database connection error", "details" => $e->getMessage()]);
  exit;
}

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
  http_response_code(405);
  echo json_encode(["error" => "Method not allowed"]);
  exit;
}

$loanId = isset($_GET["loanId"]) ? (int)$_GET["loanId"] : 0;
if ($loanId <= 0) {
  http_response_code(400);
  echo json_encode(["error" => "Missing/invalid loanId"]);
  exit;
}

try {
  $pdo->beginTransaction();

  $qLoan = $pdo->prepare("
    SELECT
      e.id_emprestimo,
      e.id_recurso,
      e.id_utilizador,
      e.estado_emprestimo,
      e.data_devolucao_efetiva
    FROM bd048_schema.emprestimo e
    WHERE e.id_emprestimo = :id
    FOR UPDATE
  ");
  $qLoan->execute([":id" => $loanId]);
  $loanRow = $qLoan->fetch();

  if (!$loanRow) {
    $pdo->rollBack();
    http_response_code(404);
    echo json_encode(["error" => "Loan not found"]);
    exit;
  }

  $currentStatus = (string)($loanRow["estado_emprestimo"] ?? "");

  if ( $currentStatus === "devolvido" || $currentStatus === "concluído") {
    $pdo->rollBack();
    http_response_code(409);
    echo json_encode(["error" => "Loan already returned", "status" => $currentStatus]);
    exit;
  }

  if ($currentStatus === "em curso") {

	  $bookId = (int)$loanRow["id_recurso"];

	  $updLoan = $pdo->prepare("
		UPDATE bd048_schema.emprestimo
		SET
		  data_devolucao_efetiva = CURRENT_DATE,
		  estado_emprestimo = 'concluído'
		WHERE id_emprestimo = :id
	  ");
	  $updLoan->execute([":id" => $loanId]);

	  $updBook = $pdo->prepare("
		UPDATE bd048_schema.recurso
		SET disponibilidade = 'disponível'
		WHERE id_recurso = :rid
	  ");
	  $updBook->execute([":rid" => $bookId]);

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
	  $fetch->execute([":id" => $loanId]);
	  $payload = $fetch->fetch();

	  $pdo->commit();

	  echo json_encode($payload ?: ["ok" => true], JSON_UNESCAPED_UNICODE);
	  exit;
  }

} catch (Throwable $e) {
  if ($pdo->inTransaction()) $pdo->rollBack();
  http_response_code(500);
  echo json_encode(["error" => "Database error", "details" => $e->getMessage()]);
  exit;
}