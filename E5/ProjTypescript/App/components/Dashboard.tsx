import React from 'react';
import { Book, Users, Clock, AlertTriangle, ArrowUp, ArrowDown } from 'lucide-react';
import { MOCK_NOTIFICATIONS } from '../constants';
import { LibraryApi } from '@/api/LibraryAPI';
import type { Notification as AppNotification } from "../types";

const StatCard = ({ title, value, change, icon: Icon, color }: any) => (
  <div className="bg-white overflow-hidden rounded-xl shadow-sm border border-gray-100 p-6">
    <div className="flex items-center">
      <div className={`p-3 rounded-lg ${color} bg-opacity-10`}>
        <Icon className={`w-6 h-6 ${color.replace('bg-', 'text-')}`} />
      </div>
      <div className="ml-4">
        <h3 className="text-sm font-medium text-gray-500 uppercase tracking-wider">{title}</h3>
        <p className="mt-1 text-2xl font-semibold text-gray-900">{value}</p>
      </div>
    </div>
    <div className="mt-4 flex items-center text-sm">
      {change.startsWith('+') ? (
        <ArrowUp className="w-4 h-4 text-green-500 mr-1" />
      ) : (
        <ArrowDown className="w-4 h-4 text-red-500 mr-1" />
      )}
      <span className={change.startsWith('+') ? 'text-green-500 font-medium' : 'text-red-500 font-medium'}>
        {change}
      </span>
      <span className="text-gray-400 ml-2">vs. mês anterior</span>
    </div>
  </div>
);

const Dashboard: React.FC = () => {
  const [showAll, setShowAll] = React.useState(false);
  const [notifications, setNotifications] = React.useState<AppNotification[]>([]);
  const [loadingNotifs, setLoadingNotifs] = React.useState(true);
  const [notifError, setNotifError] = React.useState<string | null>(null);

  React.useEffect(() => {
    let cancelled = false;

    (async () => {
      try {
        const data = await LibraryApi.listNotifications();
        if (!cancelled) setNotifications(data);
      } catch (e) {
        if (!cancelled) setNotifError(e instanceof Error ? e.message : "Unknown error");
      } finally {
        if (!cancelled) setLoadingNotifs(false);
      }
    })();

    return () => { cancelled = true; };
  }, []);
  return (
    <div className="space-y-6">
      <div
        onClick={() => console.log("card clicked")}
        className="lg:col-span-2 bg-white rounded-xl shadow-sm border border-gray-100"
      ></div>
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        <StatCard 
          title="Total de Livros" 
          value="12,450" 
          change="+12%" 
          icon={Book} 
          color="bg-blue-500" 
        />
        <StatCard 
          title="Empréstimos Ativos" 
          value="843" 
          change="+5%" 
          icon={Clock} 
          color="bg-indigo-500" 
        />
        <StatCard 
          title="Utilizadores" 
          value="3,210" 
          change="+2.4%" 
          icon={Users} 
          color="bg-emerald-500" 
        />
        <StatCard 
          title="Multas Pendentes" 
          value="€ 342,50" 
          change="-8%" 
          icon={AlertTriangle} 
          color="bg-amber-500" 
        />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Recent Notifications */}
        <div className="lg:col-span-2 bg-white rounded-xl shadow-sm border border-gray-100">
          <div className="px-6 py-5 border-b border-gray-100 flex justify-between items-center relative z-10 pointer-events-auto">
            <h3 className="text-lg font-semibold text-gray-900">Notificações Recentes</h3>
            <button
              type="button"
              onClick={() => {console.log("open modal"); setShowAll(true);}}
              className="pointer-events-auto relative z-20 text-sm text-indigo-600 hover:text-indigo-800"
            >
              Ver todas
            </button>
          </div>
          <div className="divide-y divide-gray-50">
            {notifications.map((notif) => (
              <div key={notif.id} className="p-6 flex items-start space-x-4 hover:bg-gray-50 transition-colors">
                <div className={`flex-shrink-0 w-2 h-2 mt-2 rounded-full ${
                  notif.type === 'success' ? 'bg-green-500' : 
                  notif.type === 'warning' ? 'bg-amber-500' : 'bg-blue-500'
                }`} />
                <div className="flex-1 min-w-0">
                  <p className="text-sm font-medium text-gray-900">{notif.message}</p>
                  <p className="text-xs text-gray-500 mt-1">{notif.timestamp}</p>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Quick Actions */}
        <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-6">
          <h3 className="text-lg font-semibold text-gray-900 mb-4">Acesso Rápido</h3>
          <div className="space-y-3">
            <button className="w-full text-left px-4 py-3 rounded-lg border border-gray-200 hover:bg-gray-50 flex items-center text-sm font-medium text-gray-700 transition-colors">
              <span className="w-8 h-8 rounded-full bg-blue-100 text-blue-600 flex items-center justify-center mr-3">
                <Book className="w-4 h-4" />
              </span>
              Registar Devolução
            </button>
            <button className="w-full text-left px-4 py-3 rounded-lg border border-gray-200 hover:bg-gray-50 flex items-center text-sm font-medium text-gray-700 transition-colors">
              <span className="w-8 h-8 rounded-full bg-indigo-100 text-indigo-600 flex items-center justify-center mr-3">
                <Users className="w-4 h-4" />
              </span>
              Novo Estudante
            </button>
            <button className="w-full text-left px-4 py-3 rounded-lg border border-gray-200 hover:bg-gray-50 flex items-center text-sm font-medium text-gray-700 transition-colors">
              <span className="w-8 h-8 rounded-full bg-amber-100 text-amber-600 flex items-center justify-center mr-3">
                <AlertTriangle className="w-4 h-4" />
              </span>
              Reportar Dano
            </button>
          </div>
        </div>
      </div>
      {showAll && (
      <div
        className="fixed inset-0 z-[9999] bg-black/50 flex items-center justify-center p-4"
        onClick={() => setShowAll(false)}
      >
        <div
          className="bg-white rounded-xl w-full max-w-xl p-6 shadow-2xl"
          onClick={(e) => e.stopPropagation()}
        >
          <div className="flex justify-between items-center mb-4">
            <h3 className="text-lg font-semibold">Todas as Notificações</h3>
            <button type="button" onClick={() => setShowAll(false)}>✕</button>
          </div>

          <div className="divide-y divide-gray-50 max-h-[60vh] overflow-auto">
            {notifications.map((notif) => (
              <div key={notif.id} className="py-4">
                <p className="text-sm font-medium">{notif.message}</p>
                <p className="text-xs text-gray-500 mt-1">{notif.timestamp}</p>
              </div>
            ))}
          </div>
        </div>
      </div>
    )}
    </div>
  );
};

export default Dashboard;