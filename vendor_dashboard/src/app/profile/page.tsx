// src/app/profile/page.tsx
'use client';
import { useState, useEffect } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import toast from 'react-hot-toast';
import { storeApi } from '../../lib/api';
import { Card, Btn, Input, Textarea, Badge, Stars, Spinner } from '../../components/ui';
import { useAuth } from '../../store/auth';

export default function ProfilePage() {
  const { user } = useAuth();
  const qc = useQueryClient();
  const [editing, setEditing] = useState(false);

  const { data: store, isLoading } = useQuery({
    queryKey: ['store'],
    queryFn: () => storeApi.mine().then(r => r.data),
  });

  const [form, setForm] = useState({
    store_name: '', description: '', address: '', phone: '', tags: [] as string[],
  });

  useEffect(() => {
    if (store) setForm({
      store_name: store.store_name || '',
      description: store.description || '',
      address: store.address || '',
      phone: store.phone || '',
      tags: store.tags || [],
    });
  }, [store]);

  const updateMut = useMutation({
    mutationFn: (d: any) => storeApi.update(store!.id, d),
    onSuccess: () => {
      toast.success('Store updated!');
      setEditing(false);
      qc.invalidateQueries({ queryKey: ['store'] });
    },
    onError: (e: any) => toast.error(e?.response?.data?.message || 'Update failed'),
  });

  const TAG_OPTIONS = ['bakery','cafe','restaurant','asian','western','halal','vegan','pastry','dessert','drinks'];

  if (isLoading) return <div className="flex justify-center py-24"><Spinner size={36}/></div>;

  if (!store) return (
    <div className="max-w-xl mx-auto">
      <h1 className="font-display text-2xl font-bold text-gray-900 mb-6">Setup Your Store</h1>
      <Card>
        <p className="text-gray-500 mb-4">You haven't created a store yet. Set one up to start posting deals.</p>
        <Btn variant="secondary" onClick={() => {}}>Create Store</Btn>
      </Card>
    </div>
  );

  return (
    <div className="max-w-2xl mx-auto">
      <div className="flex items-center justify-between mb-6">
        <div>
          <h1 className="font-display text-2xl font-bold text-gray-900">Store Profile</h1>
          <p className="text-sm text-gray-500">Manage your store information</p>
        </div>
        {!editing
          ? <Btn variant="outline" onClick={() => setEditing(true)}>✏️ Edit</Btn>
          : <div className="flex gap-2">
              <Btn variant="ghost" onClick={() => setEditing(false)}>Cancel</Btn>
              <Btn variant="secondary" loading={updateMut.isPending} onClick={() => updateMut.mutate(form)}>Save Changes</Btn>
            </div>
        }
      </div>

      {/* Store header */}
      <Card className="mb-6">
        <div className="flex items-center gap-5">
          <div className="w-20 h-20 rounded-2xl overflow-hidden bg-[#f0fae8] flex-shrink-0 flex items-center justify-center">
            {store.logo_url
              ? <img src={store.logo_url} alt={store.store_name} className="w-full h-full object-cover"/>
              : <span className="text-4xl">🏪</span>}
          </div>
          <div>
            <div className="flex items-center gap-2 mb-1">
              <h2 className="font-display text-xl font-bold text-gray-900">{store.store_name}</h2>
              {store.is_verified && <Badge color="green">✓ Verified</Badge>}
            </div>
            <div className="flex items-center gap-2 mb-1">
              <Stars rating={store.rating_avg || 0}/>
              <span className="text-sm text-gray-500">
                {Number(store.rating_avg || 0).toFixed(1)} ({store.rating_count || 0} reviews)
              </span>
            </div>
            <p className="text-sm text-gray-500">{store.address}</p>
          </div>
        </div>
      </Card>

      {/* Details */}
      <Card className="mb-6">
        <h3 className="font-display font-semibold text-gray-900 mb-4">Store Details</h3>
        {editing ? (
          <div className="space-y-4">
            <Input label="Store Name *" value={form.store_name} onChange={(e:any) => setForm({...form, store_name: e.target.value})}/>
            <Textarea label="Description" rows={3} value={form.description} onChange={(e:any) => setForm({...form, description: e.target.value})} placeholder="Tell customers what you sell..."/>
            <Input label="Address *" value={form.address} onChange={(e:any) => setForm({...form, address: e.target.value})}/>
            <Input label="Phone" type="tel" value={form.phone} onChange={(e:any) => setForm({...form, phone: e.target.value})}/>
            <div>
              <p className="text-sm font-semibold text-gray-700 mb-2">Store Tags</p>
              <div className="flex flex-wrap gap-2">
                {TAG_OPTIONS.map(t => (
                  <button type="button" key={t}
                    onClick={() => setForm(f => ({ ...f, tags: f.tags.includes(t) ? f.tags.filter(x=>x!==t) : [...f.tags, t] }))}
                    className={`text-xs px-3 py-1.5 rounded-full border-2 font-bold transition-all ${
                      form.tags.includes(t) ? 'bg-[#5ea820] text-white border-[#5ea820]' : 'bg-white text-gray-600 border-gray-200 hover:border-[#5ea820]'
                    }`}>
                    {t}
                  </button>
                ))}
              </div>
            </div>
          </div>
        ) : (
          <dl className="space-y-3">
            {[
              ['Store Name',  store.store_name],
              ['Description', store.description || '—'],
              ['Address',     store.address],
              ['Phone',       store.phone || '—'],
            ].map(([k,v]) => (
              <div key={k} className="flex gap-4">
                <dt className="text-sm font-semibold text-gray-500 w-28 flex-shrink-0">{k}</dt>
                <dd className="text-sm text-gray-800">{v}</dd>
              </div>
            ))}
            {store.tags?.length > 0 && (
              <div className="flex gap-4">
                <dt className="text-sm font-semibold text-gray-500 w-28 flex-shrink-0">Tags</dt>
                <dd className="flex flex-wrap gap-1">
                  {store.tags.map((t:string) => <Badge key={t} color="green">{t}</Badge>)}
                </dd>
              </div>
            )}
          </dl>
        )}
      </Card>

      {/* Account info */}
      <Card>
        <h3 className="font-display font-semibold text-gray-900 mb-4">Account</h3>
        <dl className="space-y-3">
          {[['Name', user?.name], ['Email', user?.email], ['Role', 'Vendor']].map(([k,v]) => (
            <div key={k} className="flex gap-4">
              <dt className="text-sm font-semibold text-gray-500 w-28 flex-shrink-0">{k}</dt>
              <dd className="text-sm text-gray-800">{v}</dd>
            </div>
          ))}
        </dl>
      </Card>
    </div>
  );
}
