import React, { useState } from 'react';
import { 
  Library, 
  Home, 
  BookOpen, 
  BookCopy, 
  Users, 
  Menu, 
  UserStar,
  X,
  Search,
  Bell
} from 'lucide-react';
import { ViewState } from '../types';

interface LayoutProps {
  currentView: ViewState;
  onChangeView: (view: ViewState) => void;
  children: React.ReactNode;
}

const Layout: React.FC<LayoutProps> = ({ currentView, onChangeView, children }) => {
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);

  const navItems = [
    { id: ViewState.DASHBOARD, label: 'Início', icon: Home },
    { id: ViewState.CATALOG, label: 'Catálogo', icon: BookOpen },
    { id: ViewState.LOANS, label: 'Empréstimos', icon: BookCopy },
    { id: ViewState.USERS, label: 'Utilizadores', icon: Users },
    { id: ViewState.ADMIN, label: 'Zona Administativa', icon: UserStar },
  ];

  return (
    <div className="flex h-screen bg-gray-50 overflow-hidden">
      {/* Sidebar for Desktop */}
      <aside className="hidden md:flex flex-col w-64 bg-indigo-900 text-white shadow-xl z-20">
        <div className="flex items-center gap-3 p-6 border-b border-indigo-800">
          <Library className="w-8 h-8 text-indigo-300" />
          <span className="text-xl font-bold tracking-tight">UniLib</span>
        </div>
        
        <nav className="flex-1 py-6 px-3 space-y-1">
          {navItems.map((item) => (
            <button
              key={item.id}
              onClick={() => onChangeView(item.id)}
              className={`flex items-center w-full px-3 py-2.5 text-sm font-medium rounded-lg transition-colors duration-200 group ${
                currentView === item.id 
                  ? 'bg-indigo-800 text-white shadow-sm' 
                  : 'text-indigo-100 hover:bg-indigo-800/50 hover:text-white'
              }`}
            >
              <item.icon className={`w-5 h-5 mr-3 flex-shrink-0 ${
                currentView === item.id ? 'text-white' : 'text-indigo-300 group-hover:text-white'
              }`} />
              {item.label}
            </button>
          ))}
        </nav>

        
      </aside>

      {/* Mobile Sidebar Overlay */}
      {isMobileMenuOpen && (
        <div className="fixed inset-0 z-40 bg-gray-900 bg-opacity-75 md:hidden" onClick={() => setIsMobileMenuOpen(false)}></div>
      )}

      {/* Mobile Sidebar */}
      <div className={`fixed inset-y-0 left-0 z-50 w-64 bg-indigo-900 text-white transform transition-transform duration-300 ease-in-out md:hidden ${isMobileMenuOpen ? 'translate-x-0' : '-translate-x-full'}`}>
        <div className="flex items-center justify-between p-6 border-b border-indigo-800">
          <div className="flex items-center gap-2">
             <Library className="w-6 h-6 text-indigo-300" />
             <span className="text-lg font-bold">UniLib</span>
          </div>
          <button onClick={() => setIsMobileMenuOpen(false)}>
            <X className="w-6 h-6 text-indigo-300" />
          </button>
        </div>
        <nav className="p-4 space-y-2">
           {navItems.map((item) => (
            <button
              key={item.id}
              onClick={() => {
                onChangeView(item.id);
                setIsMobileMenuOpen(false);
              }}
              className={`flex items-center w-full px-4 py-3 text-sm font-medium rounded-lg ${
                currentView === item.id ? 'bg-indigo-800' : 'hover:bg-indigo-800/50'
              }`}
            >
              <item.icon className="w-5 h-5 mr-3 text-indigo-300" />
              {item.label}
            </button>
          ))}
        </nav>
      </div>

      {/* Main Content Area */}
      <div className="flex-1 flex flex-col h-screen overflow-hidden">
        {/* Top Header */}
        <header className="bg-white shadow-sm border-b border-gray-200 z-10 flex-shrink-0">
          <div className="flex items-center justify-between px-4 py-3 sm:px-6 lg:px-8">
            <div className="flex items-center gap-4">
              <button 
                onClick={() => setIsMobileMenuOpen(true)}
                className="md:hidden p-2 rounded-md text-gray-500 hover:text-gray-900 hover:bg-gray-100"
              >
                <Menu className="w-6 h-6" />
              </button>
              <h1 className="text-xl font-semibold text-gray-900 hidden sm:block">
                {navItems.find(n => n.id === currentView)?.label}
              </h1>
            </div>

            <div className="flex items-center gap-4">
              <div className="relative hidden sm:block">
                <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                  <Search className="h-5 w-5 text-gray-400" />
                </div>
                <input 
                  type="text" 
                  className="block w-full pl-10 pr-3 py-2 border border-gray-300 rounded-md leading-5 bg-white placeholder-gray-500 focus:outline-none focus:placeholder-gray-400 focus:ring-1 focus:ring-indigo-500 focus:border-indigo-500 sm:text-sm"
                  placeholder="Pesquisar rápido..."
                />
              </div>
              {/* <button className="p-2 text-gray-400 hover:text-gray-500 relative">
                <Bell className="w-6 h-6" />
                <span className="absolute top-1.5 right-1.5 block h-2 w-2 rounded-full bg-red-500 ring-2 ring-white" />
              </button> */}
            </div>
          </div>
        </header>

        {/* Scrollable Main Content */}
        <main className="flex-1 overflow-auto bg-gray-50 p-4 sm:p-6 lg:p-8">
          <div className="max-w-7xl mx-auto">
            {children}
          </div>
        </main>
        
        {/* Footer */}
        <footer className="bg-white border-t border-gray-200 py-4 px-6 text-center text-xs text-gray-500 flex-shrink-0">
          <p>© 2025-2026 Biblioteca Universitária UniLib. Todos os direitos reservados.</p>
        </footer>
      </div>
    </div>
  );
};

export default Layout;