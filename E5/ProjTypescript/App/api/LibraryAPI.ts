import { apiCall } from "./Client";
import type { Book, Loan, Notification, User } from "../types";
import type { Notification as AppNotification } from "../types";

export const LibraryApi = {
  listBooks: () => apiCall<Book[]>("/api/books/index.php"),
  // getBook: (id: string) => apiCall<Book>(`/api/books/${id}`),

  listUsers: () => apiCall<User[]>("/api/users/index.php"),
  listLoans: () => apiCall<Loan[]>("/api/loans/index.php"),
  listNotifications: () => apiCall<AppNotification[]>("/api/notifications/index.php"),

  createLoan: (payload: { bookId: string; userId: string }) =>
    apiCall<Loan>("/api/loans/index.php", { method: "POST", body: JSON.stringify(payload) }),

  returnLoan: (loanId: string) =>
  apiCall<Loan>(`/api/loans/return/index.php?loanId=${loanId}`, { method: "POST" }),
};