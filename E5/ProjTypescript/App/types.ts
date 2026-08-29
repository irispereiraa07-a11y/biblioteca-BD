export enum UserRole {
  STUDENT = 'Estudante',
  TEACHER = 'Docente',
  ADMIN = 'Administrador'
}

export enum BookStatus {
  AVAILABLE = 'Disponível',
  LOANED = 'Emprestado',
  RESERVED = 'Reservado',
  LOST = 'Perdido'
}

export interface Book {
  id: string;
  title: string;
  author: string;
  isbn: string;
  category: string;
  status: BookStatus;
  coverUrl?: string;
  location: string;
  year: number;
}

export interface User {
  id: string;
  name: string;
  email: string;
  role: UserRole;
  fines: number;
}

export interface Loan {
  id: string;
  bookId: string;
  userId: string;
  loanDate: string;
  dueDate: string;
  returnedDate?: string;
  status: 'Active' | 'Returned' | 'Overdue';
}

export interface Notification {
  id: string;
  message: string;
  type: 'info' | 'warning' | 'success' | 'error';
  timestamp: string;
}

export enum ViewState {
  DASHBOARD = 'DASHBOARD',
  CATALOG = 'CATALOG',
  LOANS = 'LOANS',
  USERS = 'USERS',
  STATS = 'STATS',
  ADMIN = 'ADMIN'
}