import React, { useEffect, useMemo, useState } from "react";
import { LibraryApi } from "../api/LibraryAPI";
import type { Book, User, Loan } from "../types";

const Admin: React.FC = () => {
  const [books, setBooks] = useState<Book[]>([]);
  const [users, setUsers] = useState<User[]>([]);

  const [bookId, setBookId] = useState<string>("");
  const [userId, setUserId] = useState<string>("");

  const [submitting, setSubmitting] = useState(false);
  const [success, setSuccess] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const [returnLoanId, setReturnLoanId] = useState<string>("");
  const [returnSubmitting, setReturnSubmitting] = useState(false);
  const [returnSuccess, setReturnSuccess] = useState<string | null>(null);
  const [returnError, setReturnError] = useState<string | null>(null);

  const canReturn = returnLoanId.trim() !== "" && !returnSubmitting;

  useEffect(() => {
    let cancelled = false;

    (async () => {
      try {
        const [b, u] = await Promise.all([LibraryApi.listBooks(), LibraryApi.listUsers()]);
        if (!cancelled) {
          setBooks(b);
          setUsers(u);
        }
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : "Unknown error");
      }
    })();

    return () => { cancelled = true; };
  }, []);

  const canSubmit = bookId !== "" && userId !== "" && !submitting;

  async function onCreateLoan() {
    setSuccess(null);
    setError(null);
    setSubmitting(true);

    try {
      const loan: Loan = await LibraryApi.createLoan({ bookId, userId });
      setSuccess(`Empréstimo criado (ID: ${(loan as any)?.id ?? "OK"})`);
      setBookId("");
      setUserId("");
    } catch (e) {
      setError(e instanceof Error ? e.message : "Unknown error");
    } finally {
      setSubmitting(false);
    }
  }

  async function onReturnLoan() {
    setReturnSuccess(null);
    setReturnError(null);
    setReturnSubmitting(true);

    try {
      const loan = await LibraryApi.returnLoan(returnLoanId.trim());
      setReturnSuccess(`Empréstimo devolvido (ID: ${(loan as any)?.id ?? returnLoanId})`);
      setReturnLoanId("");
    } catch (e) {
      setReturnError(e instanceof Error ? e.message : "Unknown error");
    } finally {
      setReturnSubmitting(false);
    }
  }

  return (
    <div className="space-y-6">
      <div className="bg-white rounded-xl border border-gray-100 p-6">
        <h2 className="text-xl font-semibold text-gray-900">Zona Administrativa - Unilib 2025-2026 ©</h2>
        <p className="text-sm text-gray-500 mt-1">Aqui podes criar novos empréstimos ou até mesmo devolver livros.</p>
      </div>

      <div className="bg-white rounded-xl border border-gray-100 p-6 space-y-4">
        <h3 className="text-lg font-semibold text-gray-900">Adicionar Empréstimo</h3>

        {success && <div className="text-sm text-green-700 bg-green-50 border border-green-100 rounded p-3">{success}</div>}
        {error && <div className="text-sm text-red-700 bg-red-50 border border-red-100 rounded p-3">{error}</div>}

        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-1">Utilizador</label>
            <select
              value={userId}
              onChange={(e) => setUserId(e.target.value)}
              className="w-full px-3 py-2 border border-gray-300 rounded-lg"
            >
              <option value="">Selecione um utilizador…</option>
              {users.map((u) => (
                <option key={u.id} value={u.id}>
                  {u.name} — {u.email}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-1">Livro (Recurso)</label>
            <select
              value={bookId}
              onChange={(e) => setBookId(e.target.value)}
              className="w-full px-3 py-2 border border-gray-300 rounded-lg"
            >
              <option value="">Selecione um livro…</option>
              {books.map((b) => (
                <option key={b.id} value={b.id}>
                  {b.title} — {b.author}
                </option>
              ))}
            </select>
          </div>
        </div>

        <button
          type="button"
          disabled={!canSubmit}
          onClick={onCreateLoan}
          className={`px-4 py-2 rounded-lg text-white text-sm font-medium ${
            canSubmit ? "bg-indigo-600 hover:bg-indigo-700" : "bg-gray-300 cursor-not-allowed"
          }`}
        >
          {submitting ? "A criar..." : "Criar Empréstimo"}
        </button>
      </div>
      <div className="bg-white rounded-xl border border-gray-100 p-6 space-y-4">
        <h3 className="text-lg font-semibold text-gray-900">Devolver Livro</h3>

        {returnSuccess && (
          <div className="text-sm text-green-700 bg-green-50 border border-green-100 rounded p-3">
            {returnSuccess}
          </div>
        )}
        {returnError && (
          <div className="text-sm text-red-700 bg-red-50 border border-red-100 rounded p-3">
            {returnError}
          </div>
        )}

        <div>
          <label className="block text-sm font-medium text-gray-700 mb-1">ID do Empréstimo</label>
          <input
            value={returnLoanId}
            onChange={(e) => setReturnLoanId(e.target.value)}
            placeholder="Ex: 123"
            className="w-full px-3 py-2 border border-gray-300 rounded-lg"
          />
        </div>

        <button
          type="button"
          disabled={!canReturn}
          onClick={onReturnLoan}
          className={`px-4 py-2 rounded-lg text-white text-sm font-medium ${
            canReturn ? "bg-indigo-600 hover:bg-indigo-700" : "bg-gray-300 cursor-not-allowed"
          }`}
        >
          {returnSubmitting ? "A devolver..." : "Devolver Empréstimo"}
        </button>
      </div>
    </div>
  );
};

export default Admin;
