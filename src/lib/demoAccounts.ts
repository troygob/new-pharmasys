import type { UserRole } from "../types/pharmacy";

export interface DemoAccount {
  role: UserRole;
  full_name: string;
  email: string;
  password: string;
}

// Must match sql/seed_demo_accounts.sql
export const DEMO_ACCOUNTS: readonly DemoAccount[] = [
  { role: "Admin", full_name: "Dr. Elena Reyes", email: "admin@gmail.com", password: "admin" },
  { role: "Pharmacist", full_name: "Marco Villanueva, RPh", email: "pharmacist@gmail.com", password: "pharmacist" },
  { role: "Cashier", full_name: "Camille Santos", email: "cashier@gmail.com", password: "cashier" },
  { role: "Inventory Staff", full_name: "Rafael Mendoza", email: "inventory@gmail.com", password: "inventory" },
  { role: "Manager", full_name: "Clarisse Navarro", email: "manager@gmail.com", password: "manager" },
];
