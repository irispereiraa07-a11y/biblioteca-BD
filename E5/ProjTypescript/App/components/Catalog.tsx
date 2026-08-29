import React, { useEffect, useState } from 'react';
import { Search, Filter, BookOpen } from 'lucide-react';
import { Book, BookStatus } from '../types';
import { LibraryApi } from '@/api/LibraryAPI';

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

const Catalog: React.FC = () => {
  const [searchTerm, setSearchTerm] = useState('');
  const [filterCategory, setFilterCategory] = useState('Todas');

  const [books, setBooks] = useState<Book[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;

    (async () => {
      try {
        const data = await LibraryApi.listBooks();
        if (!cancelled) setBooks(data);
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

  if (loading) return <LoadingBar />;
  if (error) return <div style={{ color: "red" }}>{error}</div>;

  const filteredBooks = books.filter(book => {
    const matchesSearch = book.title.toLowerCase().includes(searchTerm.toLowerCase()) || 
                          book.author.toLowerCase().includes(searchTerm.toLowerCase());
    const matchesCategory = filterCategory === 'Todas' || book.category === filterCategory;
    return matchesSearch && matchesCategory;
  });

  const getStatusColor = (status: BookStatus) => {
    switch (status) {
      case BookStatus.AVAILABLE: return 'bg-green-100 text-green-800';
      case BookStatus.LOANED: return 'bg-yellow-100 text-yellow-800';
      case BookStatus.RESERVED: return 'bg-purple-100 text-purple-800';
      case BookStatus.LOST: return 'bg-red-100 text-red-800';
      default: return 'bg-gray-100 text-gray-800';
    }
  };

  return (
    <div className="space-y-6">
      {/* Search and Filters */}
      <div className="bg-white p-4 rounded-xl shadow-sm border border-gray-100 flex flex-col sm:flex-row gap-4 justify-between items-center">
        <div className="relative flex-1 w-full">
          <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
            <Search className="h-5 w-5 text-gray-400" />
          </div>
          <input
            type="text"
            className="block w-full pl-10 pr-3 py-2 border border-gray-300 rounded-lg focus:ring-indigo-500 focus:border-indigo-500 sm:text-sm"
            placeholder="Pesquisar por título, autor ou ISBN..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
          />
        </div>
        <div className="flex gap-2 w-full sm:w-auto">
          <select 
            className="block w-full pl-3 pr-10 py-2 text-base border-gray-300 focus:outline-none focus:ring-indigo-500 focus:border-indigo-500 sm:text-sm rounded-lg"
            value={filterCategory}
            onChange={(e) => setFilterCategory(e.target.value)}
          >
            <option>Todas</option>
            <option>Tecnologia</option>
            <option>Literatura</option>
            <option>História</option>
            <option>Ciência da Computação</option>
          </select>
          <button className="inline-flex items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-lg text-gray-700 bg-white hover:bg-gray-50">
            <Filter className="h-4 w-4 mr-2" />
            Mais Filtros
          </button>
        </div>
      </div>

      {/* Books Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
        {filteredBooks.map((book) => (
          <div key={book.id} className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden hover:shadow-md transition-shadow duration-200 flex flex-col">
            <div className="h-48 bg-gray-200 relative overflow-hidden group">
              <img 
                src={book.coverUrl} 
                alt={book.title} 
                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-110" 
              />
              <div className="absolute top-2 right-2">
                <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${getStatusColor(book.status)}`}>
                  {book.status}
                </span>
              </div>
            </div>
            <div className="p-5 flex-1 flex flex-col">
              <h3 className="text-lg font-bold text-gray-900 mb-1 line-clamp-1" title={book.title}>{book.title}</h3>
              <p className="text-sm text-gray-500 mb-3">{book.author}</p>
              
              <div className="mt-auto space-y-3">
                <div className="flex justify-between text-xs text-gray-400">
                  <span>{book.year}</span>
                  <span>{book.location}</span>
                </div>
                
                <div className="flex gap-2">
                  <button 
                    disabled={book.status !== BookStatus.AVAILABLE}
                    className={`flex-1 flex items-center justify-center px-3 py-2 border border-transparent text-sm font-medium rounded-md text-white ${
                      book.status === BookStatus.AVAILABLE 
                        ? 'bg-indigo-600 hover:bg-indigo-700' 
                        : 'bg-gray-300 cursor-not-allowed'
                    }`}
                  >
                    Reservar
                  </button>
                  <button className="flex items-center justify-center px-3 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50">
                    <BookOpen className="h-4 w-4" />
                  </button>
                </div>
              </div>
            </div>
          </div>
        ))}
      </div>
      
      {filteredBooks.length === 0 && (
        <div className="text-center py-12">
          <BookOpen className="mx-auto h-12 w-12 text-gray-400" />
          <h3 className="mt-2 text-sm font-medium text-gray-900">Nenhum livro encontrado</h3>
          <p className="mt-1 text-sm text-gray-500">Tente ajustar os termos da sua pesquisa.</p>
        </div>
      )}
    </div>
  );
};

export default Catalog;