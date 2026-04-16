// src/app/listings/page.tsx
'use client';
import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import toast from 'react-hot-toast';
import { listingsApi, storeApi } from '../../lib/api';
import { Btn, Card, Badge, Modal, Input, Textarea, Empty, Spinner } from '../../components/ui';
import clsx from 'clsx';

const STATUS_COLOR: Record<string,any> = { active:'green', sold_out:'orange', expired:'gray', cancelled:'red' };
const DIETARY = ['vegan','vegetarian','halal','gluten-free','dairy-free'];
const ALLERGENS = ['gluten','dairy','nuts','eggs','fish','shellfish','soy'];

function ListingForm({ initial, storeId, onClose }: { initial?:any; storeId:string; onClose:()=>void }) {
  const qc = useQueryClient();
  const [form, setForm] = useState({
    title: initial?.title||'', description: initial?.description||'',
    original_price: initial?.original_price||'', discounted_price: initial?.discounted_price||'',
    quantity_total: initial?.quantity_total||'',
    pickup_start: initial?.pickup_start ? new Date(initial.pickup_start).toISOString().slice(0,16) : '',
    pickup_end:   initial?.pickup_end   ? new Date(initial.pickup_end).toISOString().slice(0,16)   : '',
    dietary_tags: (initial?.dietary_tags||[]) as string[],
    allergens:    (initial?.allergens||[]) as string[],
  });

  const discount = form.original_price && form.discounted_price
    ? Math.round((1 - +form.discounted_price / +form.original_price) * 100) : 0;

  const mut = useMutation({
    mutationFn: (d:any) => initial ? listingsApi.update(initial.id, d) : listingsApi.create(storeId, d),
    onSuccess: () => { toast.success(initial ? 'Listing updated!' : 'Deal posted! 🎉'); qc.invalidateQueries({queryKey:['listings']}); onClose(); },
    onError: (e:any) => toast.error(e?.response?.data?.message || 'Failed'),
  });

  const toggle = (field:'dietary_tags'|'allergens', val:string) =>
    setForm(f => ({ ...f, [field]: f[field].includes(val) ? f[field].filter((x:string)=>x!==val) : [...f[field], val] }));

  return (
    <div className="p-6 max-h-[80vh] overflow-y-auto">
      <div className="space-y-4">
        <Input label="Item Title *" placeholder="e.g. Mixed Pastry Box" value={form.title} onChange={(e:any)=>setForm({...form,title:e.target.value})} required/>
        <Textarea label="Description" placeholder="Describe what's inside..." rows={2} value={form.description} onChange={(e:any)=>setForm({...form,description:e.target.value})}/>
        <div className="grid grid-cols-2 gap-3">
          <Input label="Original Price (RM) *" type="number" min="0" step="0.01" value={form.original_price} onChange={(e:any)=>setForm({...form,original_price:e.target.value})}/>
          <div>
            <Input label="Discounted Price (RM) *" type="number" min="0" step="0.01" value={form.discounted_price} onChange={(e:any)=>setForm({...form,discounted_price:e.target.value})}/>
            {discount>0 && <p className="text-xs text-[#ff8c00] font-bold mt-1">🔥 {discount}% savings!</p>}
          </div>
        </div>
        <Input label="Quantity *" type="number" min="1" value={form.quantity_total} onChange={(e:any)=>setForm({...form,quantity_total:e.target.value})}/>
        <div className="grid grid-cols-2 gap-3">
          <Input label="Pickup Start *" type="datetime-local" value={form.pickup_start} onChange={(e:any)=>setForm({...form,pickup_start:e.target.value})}/>
          <Input label="Pickup End *"   type="datetime-local" value={form.pickup_end}   onChange={(e:any)=>setForm({...form,pickup_end:e.target.value})}/>
        </div>
        {/* Dietary */}
        <div>
          <p className="text-sm font-semibold text-gray-700 mb-2">Dietary Tags</p>
          <div className="flex flex-wrap gap-2">
            {DIETARY.map(t => (
              <button type="button" key={t} onClick={()=>toggle('dietary_tags',t)}
                className={clsx('text-xs px-3 py-1.5 rounded-full border-2 font-bold transition-all',
                  form.dietary_tags.includes(t)?'bg-[#5ea820] text-white border-[#5ea820]':'bg-white text-gray-600 border-gray-200 hover:border-[#5ea820]')}>
                {t}
              </button>
            ))}
          </div>
        </div>
        {/* Allergens */}
        <div>
          <p className="text-sm font-semibold text-gray-700 mb-2">⚠️ Contains Allergens</p>
          <div className="flex flex-wrap gap-2">
            {ALLERGENS.map(t => (
              <button type="button" key={t} onClick={()=>toggle('allergens',t)}
                className={clsx('text-xs px-3 py-1.5 rounded-full border-2 font-bold transition-all',
                  form.allergens.includes(t)?'bg-[#ff8c00] text-white border-[#ff8c00]':'bg-white text-gray-600 border-gray-200 hover:border-[#ff8c00]')}>
                {t}
              </button>
            ))}
          </div>
        </div>
        <Btn fullWidth loading={mut.isPending} variant="secondary" onClick={()=>mut.mutate(form)}>
          {initial ? 'Update Listing' : '🍱 Post Deal'}
        </Btn>
      </div>
    </div>
  );
}

export default function ListingsPage() {
  const qc = useQueryClient();
  const [statusFilter, setStatusFilter] = useState('all');
  const [creating, setCreating] = useState(false);
  const [editing, setEditing] = useState<any>(null);

  const { data: store } = useQuery({ queryKey:['store'], queryFn:()=>storeApi.mine().then(r=>r.data) });
  const { data: listings=[], isLoading } = useQuery({
    queryKey: ['listings', store?.id],
    queryFn: () => listingsApi.byStore(store!.id).then(r=>r.data),
    enabled: !!store?.id,
  });

  const cancelMut = useMutation({
    mutationFn: (id:string) => listingsApi.cancel(id),
    onSuccess: () => { toast.success('Listing cancelled'); qc.invalidateQueries({queryKey:['listings']}); },
  });

  const statuses = ['all','active','sold_out','expired','cancelled'];
  const filtered = statusFilter==='all' ? listings : listings.filter((l:any)=>l.status===statusFilter);

  return (
    <div>
      <div className="flex items-center justify-between mb-6">
        <div>
          <h1 className="font-display text-2xl font-bold text-gray-900">My Listings</h1>
          <p className="text-sm text-gray-500">{listings.filter((l:any)=>l.status==='active').length} active deals</p>
        </div>
        <Btn variant="secondary" leftIcon="+" onClick={()=>setCreating(true)}>Post New Deal</Btn>
      </div>

      {/* Status filter */}
      <div className="flex gap-2 mb-6 overflow-x-auto pb-1">
        {statuses.map(s => (
          <button key={s} onClick={()=>setStatusFilter(s)}
            className={clsx('flex-shrink-0 text-xs font-bold px-4 py-2 rounded-full border-2 capitalize transition-all',
              statusFilter===s ? 'bg-[#ff8c00] text-white border-[#ff8c00]' : 'bg-white text-gray-500 border-gray-200 hover:border-[#ff8c00]')}>
            {s==='all'?'All':s.replace('_',' ')}
            <span className="ml-1 opacity-70">
              ({s==='all' ? listings.length : listings.filter((l:any)=>l.status===s).length})
            </span>
          </button>
        ))}
      </div>

      {isLoading ? <div className="flex justify-center py-20"><Spinner size={32}/></div>
        : filtered.length===0 ? <Empty icon="🏷️" title="No listings" desc="Post your first deal to start rescuing food!" action={<Btn variant="secondary" onClick={()=>setCreating(true)}>Post a Deal</Btn>}/>
        : (
          <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-5">
            {filtered.map((l:any) => (
              <Card key={l.id} padding="none" className="overflow-hidden">
                <div className="relative h-36 bg-gray-100">
                  {l.image_url ? <img src={l.image_url} alt={l.title} className="w-full h-full object-cover"/> : <div className="w-full h-full flex items-center justify-center text-5xl">🍱</div>}
                  <div className="absolute top-2 left-2"><Badge color={STATUS_COLOR[l.status]||'gray'}>{l.status.replace('_',' ')}</Badge></div>
                  {l.discount_pct>0 && <div className="absolute top-2 right-2 bg-[#ff8c00] text-white text-xs font-black px-2 py-1 rounded-lg">{Math.round(l.discount_pct)}% OFF</div>}
                </div>
                <div className="p-4">
                  <h3 className="font-display font-semibold text-gray-900 mb-1 truncate">{l.title}</h3>
                  <div className="flex items-baseline gap-2 mb-2">
                    <span className="text-[#ff8c00] font-black text-lg">RM{Number(l.discounted_price).toFixed(2)}</span>
                    <span className="text-gray-400 text-sm line-through">RM{Number(l.original_price).toFixed(2)}</span>
                  </div>
                  <div className="flex items-center gap-3 text-xs text-gray-500 mb-3">
                    <span>📦 {l.quantity_available}/{l.quantity_total}</span>
                    <span>⏰ {new Date(l.pickup_end).toLocaleTimeString([],{hour:'2-digit',minute:'2-digit'})}</span>
                  </div>
                  {l.status==='active' && (
                    <div className="flex gap-2">
                      <button onClick={()=>setEditing(l)} className="flex-1 text-xs font-bold py-2 rounded-lg bg-[#f0fae8] text-[#5ea820] hover:bg-[#d8f3be] transition-colors">✏️ Edit</button>
                      <button onClick={()=>cancelMut.mutate(l.id)} className="flex-1 text-xs font-bold py-2 rounded-lg bg-red-50 text-red-500 hover:bg-red-100 transition-colors">🗑️ Cancel</button>
                    </div>
                  )}
                </div>
              </Card>
            ))}
          </div>
        )}

      <Modal open={creating} onClose={()=>setCreating(false)} title="Post a New Deal">
        {store && <ListingForm storeId={store.id} onClose={()=>setCreating(false)}/>}
      </Modal>
      <Modal open={!!editing} onClose={()=>setEditing(null)} title="Edit Listing">
        {store && editing && <ListingForm storeId={store.id} initial={editing} onClose={()=>setEditing(null)}/>}
      </Modal>
    </div>
  );
}
