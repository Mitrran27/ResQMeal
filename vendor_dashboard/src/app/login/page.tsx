// src/app/login/page.tsx
'use client';
import { useState } from 'react';
import { useRouter } from 'next/navigation';
import toast from 'react-hot-toast';
import { useAuth } from '../../store/auth';
import { Btn, Input } from '../../components/ui';

export default function LoginPage() {
  const router = useRouter();
  const { login, loading } = useAuth();
  const [email, setEmail] = useState('');
  const [pass,  setPass]  = useState('');

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      await login(email, pass);
      toast.success('Welcome back!');
      router.push('/dashboard');
    } catch (err: any) {
      toast.error(err?.response?.data?.message ?? err?.message ?? 'Login failed');
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-[#f0fae8] via-white to-[#fff5eb] px-4">
      <div className="w-full max-w-md">
        {/* Logo */}
        <div className="text-center mb-8">
          <div className="w-20 h-20 mx-auto mb-4 rounded-3xl flex items-center justify-center text-4xl shadow-lg" style={{background:'linear-gradient(135deg,#ff8c00,#ffd100)'}}>🏪</div>
          <h1 className="font-display text-3xl font-bold"><span className="text-[#5ea820]">ResQ</span><span className="text-[#ff8c00]">Meal</span></h1>
          <span className="inline-block mt-1 px-3 py-1 bg-[#fff5eb] text-[#ff8c00] text-xs font-bold rounded-full">Vendor Dashboard</span>
        </div>

        <div className="bg-white rounded-3xl shadow-xl p-8 border border-gray-100">
          <h2 className="font-display text-xl font-bold text-gray-900 mb-1">Sign in to your account</h2>
          <p className="text-sm text-gray-500 mb-6">Manage listings, orders and analytics</p>
          <form onSubmit={submit} className="space-y-4">
            <Input label="Business Email" type="email" placeholder="you@store.com" value={email} onChange={(e:any)=>setEmail(e.target.value)} required/>
            <Input label="Password" type="password" placeholder="••••••••" value={pass} onChange={(e:any)=>setPass(e.target.value)} required/>
            <Btn type="submit" fullWidth loading={loading} variant="secondary" size="lg">Sign In</Btn>
          </form>
          <p className="text-center text-sm text-gray-400 mt-6">
            Need an account? <a href="#" className="text-[#5ea820] font-bold hover:underline">Register your store</a>
          </p>
        </div>

        <p className="text-center text-xs text-gray-400 mt-6">Test credentials: vendor@resqmeal.com / ResQMeal@123</p>
      </div>
    </div>
  );
}
