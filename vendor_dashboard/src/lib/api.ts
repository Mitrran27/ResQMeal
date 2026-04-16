// src/lib/api.ts
import axios from 'axios';
import Cookies from 'js-cookie';

const BASE = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3000/api';

export const api = axios.create({ baseURL: BASE, headers: { 'Content-Type': 'application/json' }, timeout: 15000 });

api.interceptors.request.use(cfg => {
  const t = Cookies.get('access_token');
  if (t) cfg.headers.Authorization = `Bearer ${t}`;
  return cfg;
});

api.interceptors.response.use(r => r, async err => {
  const orig = err.config;
  if (err.response?.status === 401 && !orig._retry) {
    orig._retry = true;
    try {
      const ref = Cookies.get('refresh_token');
      if (!ref) throw new Error();
      const { data } = await axios.post(`${BASE}/auth/refresh`, { refresh_token: ref });
      Cookies.set('access_token', data.access_token, { expires: 7 });
      orig.headers.Authorization = `Bearer ${data.access_token}`;
      return api(orig);
    } catch {
      Cookies.remove('access_token'); Cookies.remove('refresh_token');
      window.location.href = '/login';
    }
  }
  return Promise.reject(err);
});

// ── Typed API helpers ──────────────────────────────────────────
export const authApi = {
  login:   (d: any) => api.post('/auth/login', d),
  refresh: (t: string) => api.post('/auth/refresh', { refresh_token: t }),
  me:      () => api.get('/auth/me'),
};

export const storeApi = {
  mine:   () => api.get('/stores/mine'),
  create: (d: any) => api.post('/stores', d),
  update: (id: string, d: any) => api.patch(`/stores/${id}`, d),
};

export const listingsApi = {
  byStore: (storeId: string, status?: string) => api.get(`/stores/${storeId}/listings`, { params: status ? { status } : {} }),
  create:  (storeId: string, d: any) => api.post(`/stores/${storeId}/listings`, d),
  update:  (id: string, d: any) => api.patch(`/listings/${id}`, d),
  cancel:  (id: string) => api.delete(`/listings/${id}`),
};

export const reservationsApi = {
  byStore:      (storeId: string, status?: string) => api.get(`/reservations/store/${storeId}`, { params: status ? { status } : {} }),
  markCollected:(id: string) => api.patch(`/reservations/${id}/collected`),
  markNoShow:   (id: string) => api.patch(`/reservations/${id}/no-show`),
};

export const analyticsApi = {
  dashboard: (storeId: string, period: string) => api.get(`/analytics/${storeId}`, { params: { period } }),
};

export const reviewsApi = {
  byStore: (storeId: string) => api.get(`/stores/${storeId}/reviews`),
};
