// src/components/layout/Sidebar.tsx
'use client';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import clsx from 'clsx';
import { useAuth } from '../../store/auth';

const NAV = [
  { href:'/dashboard',  icon:'📊', label:'Dashboard' },
  { href:'/listings',   icon:'🏷️', label:'Listings'  },
  { href:'/orders',     icon:'📦', label:'Orders'    },
  { href:'/analytics',  icon:'📈', label:'Analytics' },
  { href:'/reviews',    icon:'⭐', label:'Reviews'   },
  { href:'/profile',    icon:'🏪', label:'Store'     },
];

export default function Sidebar() {
  const path = usePathname();
  const { user, logout } = useAuth();

  return (
    <aside className="fixed left-0 top-0 h-screen w-60 bg-white border-r border-gray-100 flex flex-col z-30">
      {/* Logo */}
      <div className="px-6 py-5 border-b border-gray-100">
        <div className="flex items-center gap-3">
          <div className="w-9 h-9 rounded-xl bg-[#f0fae8] flex items-center justify-center text-xl">🍱</div>
          <div>
            <p className="font-display font-bold text-base leading-tight">
              <span className="text-[#5ea820]">ResQ</span><span className="text-[#ff8c00]">Meal</span>
            </p>
            <p className="text-[10px] text-gray-400 font-semibold uppercase tracking-wide">Vendor</p>
          </div>
        </div>
      </div>

      {/* Nav */}
      <nav className="flex-1 px-3 py-4 space-y-1 overflow-y-auto">
        {NAV.map(item => {
          const active = path === item.href || (item.href !== '/dashboard' && path.startsWith(item.href));
          return (
            <Link key={item.href} href={item.href}
              className={clsx('flex items-center gap-3 px-4 py-2.5 rounded-xl text-sm font-bold transition-all',
                active ? 'bg-[#f0fae8] text-[#5ea820]' : 'text-gray-500 hover:bg-gray-50 hover:text-gray-800')}>
              <span className="text-base">{item.icon}</span>
              {item.label}
            </Link>
          );
        })}
      </nav>

      {/* User + logout */}
      <div className="px-4 py-4 border-t border-gray-100">
        <div className="flex items-center gap-3 mb-3">
          <div className="w-8 h-8 rounded-full bg-[#d8f3be] flex items-center justify-center text-sm font-black text-[#336a0f]">
            {user?.name?.[0]?.toUpperCase() ?? 'V'}
          </div>
          <div className="flex-1 min-w-0">
            <p className="text-sm font-bold text-gray-800 truncate">{user?.name ?? 'Vendor'}</p>
            <p className="text-xs text-gray-400 truncate">{user?.email ?? ''}</p>
          </div>
        </div>
        <button onClick={logout}
          className="w-full text-left text-xs text-gray-400 hover:text-red-500 transition-colors font-semibold px-1 py-1">
          Sign out →
        </button>
      </div>
    </aside>
  );
}
