// src/app/dashboard/layout.tsx
'use client';
import { useEffect } from 'react';
import { useRouter } from 'next/navigation';
import Sidebar from '../../components/layout/Sidebar';
import { useAuth } from '../../store/auth';

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  const { user, fetchMe } = useAuth();
  const router = useRouter();
  useEffect(() => {
    const t = document.cookie.includes('access_token');
    if (!t && !user) { router.replace('/login'); return; }
    if (!user) fetchMe();
  }, []);
  return (
    <div className="flex min-h-screen">
      <Sidebar/>
      <main className="ml-60 flex-1 min-h-screen bg-[#fafaf8]">
        <div className="max-w-7xl mx-auto px-6 py-8">{children}</div>
      </main>
    </div>
  );
}
