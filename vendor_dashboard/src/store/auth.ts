// src/store/auth.ts
import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import Cookies from 'js-cookie';
import { authApi } from '../lib/api';

interface User { id: string; name: string; email: string; role: string; }
interface AuthStore {
  user: User | null;
  loading: boolean;
  login: (email: string, password: string) => Promise<void>;
  logout: () => void;
  fetchMe: () => Promise<void>;
}

export const useAuth = create<AuthStore>()(persist((set) => ({
  user: null,
  loading: false,
  login: async (email, password) => {
    set({ loading: true });
    try {
      const { data } = await authApi.login({ email, password });
      if (data.user.role !== 'vendor') throw new Error('Not a vendor account');
      Cookies.set('access_token',  data.access_token,  { expires: 7 });
      Cookies.set('refresh_token', data.refresh_token, { expires: 30 });
      set({ user: data.user, loading: false });
    } catch (e) { set({ loading: false }); throw e; }
  },
  logout: () => {
    Cookies.remove('access_token'); Cookies.remove('refresh_token');
    set({ user: null });
    window.location.href = '/login';
  },
  fetchMe: async () => {
    try { const { data } = await authApi.me(); set({ user: data }); }
    catch { set({ user: null }); }
  },
}), { name: 'resqmeal-vendor', partialize: s => ({ user: s.user }) }));
