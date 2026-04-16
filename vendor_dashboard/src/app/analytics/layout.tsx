// src/app/analytics/layout.tsx
import DashboardLayout from '../dashboard/layout';
export default function L({ children }: { children: React.ReactNode }) {
  return <DashboardLayout>{children}</DashboardLayout>;
}
