import React, { useEffect, useMemo, useState } from "react";
import { LibraryApi } from "../api/LibraryAPI";
import type { Loan } from "../types";

function LoadingBar() {
  return (
    <div style={{ height: 4, background: "#eeeeee0a", width: "100%" }}>
      <div
        style={{
          height: "100%",
          width: "100%",
          background: "#3bf64bff",
          animation: "loading 1.2s linear infinite",
        }}
      />
      <style>
        {`
          @keyframes loading {
            0% { transform: translateX(-100%); }
            100% { transform: translateX(100%); }
          }
        `}
      </style>
    </div>
  );
}

const Loans: React.FC = () => {
  const [searchTerm, setSearchTerm] = useState("");
  const [loans, setLoans] = useState<Loan[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;

    (async () => {
      try {
        const data = await LibraryApi.listLoans();
        if (!cancelled) setLoans(data);
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : "Unknown error");
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();

    return () => {
      cancelled = true;
    };
  }, []);

  const filteredLoans = useMemo(() => {
    const q = searchTerm.trim().toLowerCase();
    if (!q) return loans;

    return loans.filter((l: any) => {
      // These fields depend on what your backend returns.
      // The PHP above returns bookTitle + userName.
      const haystack = [
        l.id,
        l.status,
        l.bookTitle,
        l.username,
        l.loandate,
        l.duedate,
        l.expectedduedate,
      ]
        .filter(Boolean)
        .join(" ")
        .toLowerCase();

      return haystack.includes(q);
    });
  }, [loans, searchTerm]);

  if (loading) return <LoadingBar />;
  if (error) return <div style={{ color: "red" }}>{error}</div>;

  return (
    <div className="space-y-6">
      <div className="bg-white p-4 rounded-xl shadow-sm border border-gray-100 flex flex-col sm:flex-row gap-4 justify-between items-center">
        <input
          value={searchTerm}
          onChange={(e) => setSearchTerm(e.target.value)}
          placeholder="Pesquisar por utilizador, livro, estado..."
          className="block w-full sm:w-96 px-3 py-2 border border-gray-300 rounded-lg"
        />
      </div>

      <div className="bg-white rounded-xl border border-gray-100 overflow-hidden">
        <table className="min-w-full divide-y divide-gray-200">
          <thead className="bg-gray-50">
            <tr>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">ID</th>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Livro</th>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Utilizador</th>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Data Empréstimo</th>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Data Limite & Entrega</th>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Data Prevista de Entrega</th>
              <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase">Estado</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-gray-100">
            {filteredLoans.map((l: any) => (
              <tr key={l.id} className="hover:bg-gray-50">
                <td className="px-4 py-3 text-sm text-gray-700">{l.id}</td>
                <td className="px-4 py-3 text-sm text-gray-900">{l.bookTitle ?? l.bookId}</td>
                <td className="px-4 py-3 text-sm text-gray-900">{l.username ?? l.userId}</td>
                <td className="px-4 py-3 text-sm text-gray-700">{l.loandate}</td>
                <td className="px-4 py-3 text-sm text-gray-700">{l.duedate}</td>
                <td className="px-4 py-3 text-sm text-gray-700">{l.expectedduedate}</td>
                <td className="px-4 py-3 text-sm">
                <span
                  className={[
                    "inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-medium border",
                    l.status === "concluído" || l.status === "concluido"
                      ? "bg-green-50 text-green-700 border-green-200"
                      : l.status === "em curso"
                      ? "bg-yellow-50 text-yellow-800 border-yellow-200"
                      : l.status === "Em atraso"
                      ? "bg-red-50 text-red-700 border-red-200"
                      : "bg-gray-50 text-gray-700 border-gray-200",
                  ].join(" ")}
                >
                  {l.status}
                </span>
              </td>
              </tr>
            ))}
          </tbody>
        </table>

        {filteredLoans.length === 0 && (
          <div className="text-center py-12 text-gray-500">Nenhum empréstimo encontrado.</div>
        )}
      </div>
    </div>
  );
};

export default Loans;
