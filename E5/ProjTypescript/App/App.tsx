import React, { useEffect, useState } from 'react';
import { User, ViewState } from './types';
import Layout from './components/Layout';
import Dashboard from './components/Dashboard';
import Catalog from './components/Catalog';
import Loans from './components/Loans';
import Admin from './components/Admin';
import GeminiChat from './components/GeminiChat';
import { Search, AlertTriangle, CheckCircle, Mail } from 'lucide-react';
import { LibraryApi } from './api/LibraryAPI';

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

const Users = () => {
  const [searchTerm, setSearchTerm] = useState('');
  const [users, setUsers] = useState<User[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;

    (async () => {
      try {
        const data = await LibraryApi.listUsers();
        if (!cancelled) setUsers(data);
      } catch (e) {
        if (!cancelled) {
          setError(e instanceof Error ? e.message : "Unknown error");
        }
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

  const filteredUsers = users.filter(user => 
    user.name.toLowerCase().includes(searchTerm.toLowerCase()) || 
    user.email.toLowerCase().includes(searchTerm.toLowerCase())
  );

  return (
    <div className="space-y-6">
       {/* Search Bar */}
       <div className="bg-white p-4 rounded-xl shadow-sm border border-gray-100 flex items-center gap-4">
         <div className="relative flex-1">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-5 w-5 text-gray-400" />
            <input 
              type="text" 
              placeholder="Pesquisar utilizadores por nome ou email..." 
              className="w-full pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:ring-indigo-500 focus:border-indigo-500 focus:outline-none"
              value={searchTerm}
              onChange={e => setSearchTerm(e.target.value)}
            />
         </div>
       </div>

       {/* Table */}
       <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
         <div className="overflow-x-auto">
           <table className="min-w-full divide-y divide-gray-200">
             <thead className="bg-gray-50">
               <tr>
                 <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Utilizador</th>
                 <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Função</th>
                 <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status Financeiro</th>
                 <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Ações</th>
               </tr>
             </thead>
             <tbody className="bg-white divide-y divide-gray-200">
               {filteredUsers.map(user => (
                 <tr key={user.id} className="hover:bg-gray-50 transition-colors">
                   <td className="px-6 py-4 whitespace-nowrap">
                     <div className="flex items-center">
                       <div className="h-10 w-10 flex-shrink-0 bg-indigo-100 rounded-full flex items-center justify-center text-indigo-600 font-bold text-sm">
                         {user.name.charAt(0)}
                       </div>
                       <div className="ml-4">
                         <div className="text-sm font-medium text-gray-900">{user.name}</div>
                         <div className="text-sm text-gray-500">{user.email}</div>
                       </div>
                     </div>
                   </td>
                   <td className="px-6 py-4 whitespace-nowrap">
                     <span className="px-2.5 py-0.5 inline-flex text-xs font-medium rounded-full bg-blue-100 text-blue-800">
                       {user.role}
                     </span>
                   </td>
                   <td className="px-6 py-4 whitespace-nowrap">
                     {user.fines > 0 ? (
                       <div className="flex items-center text-red-700 bg-red-50 px-3 py-1.5 rounded-full w-fit border border-red-100">
                         <AlertTriangle className="w-4 h-4 mr-2" />
                         <span className="text-sm font-semibold">Multa: € {user.fines.toFixed(2)}</span>
                       </div>
                     ) : (
                       <div className="flex items-center text-green-700 bg-green-50 px-3 py-1.5 rounded-full w-fit border border-green-100">
                         <CheckCircle className="w-4 h-4 mr-2" />
                         <span className="text-sm font-medium">Regular</span>
                       </div>
                     )}
                   </td>
                   <td className="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                     <button className="text-indigo-600 hover:text-indigo-900 flex items-center justify-end gap-2 ml-auto">
                       <Mail className="w-4 h-4" /> Contactar
                     </button>
                   </td>
                 </tr>
               ))}
               {filteredUsers.length === 0 && (
                 <tr>
                   <td colSpan={4} className="px-6 py-12 text-center text-gray-500 text-sm">
                     Nenhum utilizador encontrado para esta pesquisa.
                   </td>
                 </tr>
               )}
             </tbody>
           </table>
         </div>
       </div>
    </div>
  );
};

function App() {
  const [currentView, setCurrentView] = useState<ViewState>(ViewState.DASHBOARD);

  const renderContent = () => {
    switch (currentView) {
      case ViewState.DASHBOARD:
        return <Dashboard />;
      case ViewState.CATALOG:
        return <Catalog />;
      case ViewState.LOANS:
        return <Loans />;
      case ViewState.USERS:
        return <Users />;
      case ViewState.ADMIN:
        return <Admin />;
      default:
        return <Dashboard />;
    }
  };

  return (
    <>
      <Layout currentView={currentView} onChangeView={setCurrentView}>
        {renderContent()}
      </Layout>
      <GeminiChat />
    </>
  );
}

export default App;