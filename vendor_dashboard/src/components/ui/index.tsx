// src/components/ui/index.tsx
'use client';
import React from 'react';
import clsx from 'clsx';

/* ── Button ── */
export function Btn({ children, variant='primary', size='md', loading, fullWidth, className, ...p }:
  { variant?:'primary'|'secondary'|'ghost'|'danger'|'outline'; size?:'sm'|'md'|'lg'; loading?:boolean; fullWidth?:boolean; className?:string; [k:string]:any }) {
  const v = { primary:'bg-[#5ea820] text-white hover:bg-[#4e8f1a]', secondary:'bg-[#ff8c00] text-white hover:bg-[#e67e00]',
    ghost:'bg-transparent text-[#5ea820] hover:bg-[#f0fae8]', danger:'bg-red-500 text-white hover:bg-red-600',
    outline:'bg-white border-2 border-[#5ea820] text-[#5ea820] hover:bg-[#f0fae8]' };
  const s = { sm:'px-3 py-1.5 text-xs', md:'px-5 py-2.5 text-sm', lg:'px-7 py-3 text-base' };
  return (
    <button className={clsx('inline-flex items-center justify-center gap-2 font-bold rounded-full transition-all disabled:opacity-50 active:scale-95',v[variant],s[size],fullWidth&&'w-full',className)}
      disabled={loading||p.disabled} {...p}>
      {loading && <span className="w-4 h-4 border-2 border-current border-t-transparent rounded-full animate-spin"/>}
      {children}
    </button>
  );
}

/* ── Card ── */
export function Card({ children, className, padding='md' }:
  { children:React.ReactNode; className?:string; padding?:'none'|'sm'|'md'|'lg' }) {
  const p = { none:'',sm:'p-3',md:'p-5',lg:'p-7' };
  return <div className={clsx('bg-white rounded-2xl border border-gray-100 shadow-sm',p[padding],className)}>{children}</div>;
}

/* ── Badge ── */
export function Badge({ children, color='green' }:
  { children:React.ReactNode; color?:'green'|'orange'|'yellow'|'gray'|'red'|'blue' }) {
  const c = { green:'bg-green-100 text-green-700', orange:'bg-orange-100 text-orange-600',
    yellow:'bg-yellow-100 text-yellow-700', gray:'bg-gray-100 text-gray-600',
    red:'bg-red-100 text-red-700', blue:'bg-blue-100 text-blue-700' };
  return <span className={clsx('inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-bold',c[color])}>{children}</span>;
}

/* ── Input ── */
export function Input({ label, error, className, ...p }: { label?:string; error?:string; className?:string; [k:string]:any }) {
  return (
    <div className="flex flex-col gap-1">
      {label && <label className="text-sm font-semibold text-gray-700">{label}</label>}
      <input className={clsx('w-full rounded-xl border bg-white px-4 py-2.5 text-sm outline-none transition-all',
        'focus:border-[#5ea820] focus:ring-2 focus:ring-[#5ea820]/20 placeholder:text-gray-400',
        error?'border-red-400':'border-gray-200 hover:border-gray-300',className)} {...p}/>
      {error && <p className="text-xs text-red-500">{error}</p>}
    </div>
  );
}

/* ── Select ── */
export function Select({ label, options, className, ...p }:
  { label?:string; options:{value:string;label:string}[]; className?:string; [k:string]:any }) {
  return (
    <div className="flex flex-col gap-1">
      {label && <label className="text-sm font-semibold text-gray-700">{label}</label>}
      <select className={clsx('w-full rounded-xl border border-gray-200 bg-white px-4 py-2.5 text-sm outline-none focus:border-[#5ea820] focus:ring-2 focus:ring-[#5ea820]/20',className)} {...p}>
        {options.map(o=><option key={o.value} value={o.value}>{o.label}</option>)}
      </select>
    </div>
  );
}

/* ── Textarea ── */
export function Textarea({ label, error, className, ...p }: { label?:string; error?:string; className?:string; [k:string]:any }) {
  return (
    <div className="flex flex-col gap-1">
      {label && <label className="text-sm font-semibold text-gray-700">{label}</label>}
      <textarea className={clsx('w-full rounded-xl border bg-white px-4 py-2.5 text-sm outline-none resize-none transition-all',
        'focus:border-[#5ea820] focus:ring-2 focus:ring-[#5ea820]/20 placeholder:text-gray-400',
        error?'border-red-400':'border-gray-200',className)} {...p}/>
      {error && <p className="text-xs text-red-500">{error}</p>}
    </div>
  );
}

/* ── Stat card ── */
export function StatCard({ label, value, sub, icon, color='green' }:
  { label:string; value:string|number; sub?:string; icon:string; color?:'green'|'orange'|'yellow'|'red' }) {
  const c = { green:'text-[#5ea820]', orange:'text-[#ff8c00]', yellow:'text-[#f0bc00]', red:'text-red-500' };
  return (
    <Card>
      <div className="flex items-center justify-between mb-3">
        <p className="text-xs font-semibold text-gray-500 uppercase tracking-wide">{label}</p>
        <span className="text-2xl">{icon}</span>
      </div>
      <p className={clsx('font-display text-3xl font-black',c[color])}>{value}</p>
      {sub && <p className="text-xs text-gray-400 mt-1">{sub}</p>}
    </Card>
  );
}

/* ── Stars ── */
export function Stars({ rating, size=14 }: { rating:number; size?:number }) {
  return (
    <span className="inline-flex gap-0.5">
      {[1,2,3,4,5].map(s=>(
        <svg key={s} width={size} height={size} viewBox="0 0 24 24">
          <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"
            fill={s<=Math.round(rating)?'#ffd100':'#e5e5df'} stroke={s<=Math.round(rating)?'#f0bc00':'#d0d0c8'} strokeWidth="1"/>
        </svg>
      ))}
    </span>
  );
}

/* ── Loading ── */
export function Spinner({ size=20 }: { size?:number }) {
  return <span style={{width:size,height:size}} className="inline-block border-2 border-[#5ea820] border-t-transparent rounded-full animate-spin"/>;
}

/* ── Empty state ── */
export function Empty({ icon='📭', title, desc, action }: { icon?:string; title:string; desc?:string; action?:React.ReactNode }) {
  return (
    <div className="flex flex-col items-center justify-center py-20 text-center">
      <div className="text-5xl mb-4">{icon}</div>
      <h3 className="font-display font-semibold text-gray-700 mb-2">{title}</h3>
      {desc && <p className="text-sm text-gray-400 mb-6 max-w-xs">{desc}</p>}
      {action}
    </div>
  );
}

/* ── Modal ── */
export function Modal({ open, onClose, title, children, maxWidth=520 }:
  { open:boolean; onClose:()=>void; title?:string; children:React.ReactNode; maxWidth?:number }) {
  if (!open) return null;
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4" style={{background:'rgba(0,0,0,0.45)',backdropFilter:'blur(4px)'}} onClick={onClose}>
      <div className="bg-white rounded-3xl w-full shadow-2xl animate-fadeIn overflow-hidden" style={{maxWidth}} onClick={e=>e.stopPropagation()}>
        {title && (
          <div className="flex items-center justify-between px-6 py-4 border-b border-gray-100">
            <h3 className="font-display font-semibold text-gray-900">{title}</h3>
            <button onClick={onClose} className="w-8 h-8 flex items-center justify-center rounded-full text-gray-400 hover:bg-gray-100 transition-colors">✕</button>
          </div>
        )}
        {children}
      </div>
    </div>
  );
}
