import { Book, BookStatus, Loan, Notification, User, UserRole } from './types';

export const MOCK_BOOKS: Book[] = [
  {
    id: '1',
    title: 'Engenharia de Software Moderna',
    author: 'Marco Tulio Valente',
    isbn: '978-1234567890',
    category: 'Tecnologia',
    status: BookStatus.AVAILABLE,
    location: 'Estante A1',
    year: 2020,
    coverUrl: 'https://picsum.photos/200/300?random=1'
  },
  {
    id: '2',
    title: 'Clean Code',
    author: 'Robert C. Martin',
    isbn: '978-0132350884',
    category: 'Tecnologia',
    status: BookStatus.LOANED,
    location: 'Estante A2',
    year: 2008,
    coverUrl: 'https://picsum.photos/200/300?random=2'
  },
  {
    id: '3',
    title: 'Dom Casmurro',
    author: 'Machado de Assis',
    isbn: '978-8572325321',
    category: 'Literatura',
    status: BookStatus.AVAILABLE,
    location: 'Estante B5',
    year: 1899,
    coverUrl: 'https://picsum.photos/200/300?random=3'
  },
  {
    id: '4',
    title: 'Introdução à Algoritmos',
    author: 'Thomas H. Cormen',
    isbn: '978-0262033848',
    category: 'Ciência da Computação',
    status: BookStatus.RESERVED,
    location: 'Estante A3',
    year: 2009,
    coverUrl: 'https://picsum.photos/200/300?random=4'
  },
  {
    id: '5',
    title: 'Sapiens: Uma Breve História da Humanidade',
    author: 'Yuval Noah Harari',
    isbn: '978-0062316097',
    category: 'História',
    status: BookStatus.AVAILABLE,
    location: 'Estante C1',
    year: 2011,
    coverUrl: 'https://picsum.photos/200/300?random=5'
  }
];

export const MOCK_USERS: User[] = [
  { id: 'u1', name: 'Ana Silva', email: 'ana.silva@uni.edu', role: UserRole.STUDENT, fines: 0 },
  { id: 'u2', name: 'Dr. João Santos', email: 'joao.santos@uni.edu', role: UserRole.TEACHER, fines: 0 },
  { id: 'u3', name: 'Carlos Admin', email: 'admin@uni.edu', role: UserRole.ADMIN, fines: 0 },
  { id: 'u4', name: 'Beatriz Costa', email: 'bia.costa@uni.edu', role: UserRole.STUDENT, fines: 5.50 }
];

export const MOCK_LOANS: Loan[] = [
  { id: 'l1', bookId: '2', userId: 'u1', loanDate: '2023-10-01', dueDate: '2023-10-15', status: 'Active' },
  { id: 'l2', bookId: '4', userId: 'u4', loanDate: '2023-09-20', dueDate: '2023-10-04', status: 'Overdue' }
];

export const MOCK_NOTIFICATIONS: Notification[] = [
  { id: 'n1', message: 'Livro "Clean Code" devolvido com sucesso.', type: 'success', timestamp: 'Há 5 min' },
  { id: 'n2', message: 'Reserva expirada para "Introdução à Algoritmos".', type: 'warning', timestamp: 'Há 2 horas' },
  { id: 'n3', message: 'Backup do MongoDB realizado.', type: 'info', timestamp: 'Há 1 dia' }
];


