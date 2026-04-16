// src/app/orders/page.tsx
'use client';
import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import toast from 'react-hot-toast';
import { reservationsApi, storeApi } from '../../lib/api';
import { Badge, Card, Empty, Spinner, Btn } from '../../components/ui';
import clsx from 'clsx';

const STATUS_COLOR: Record<string,any> = { reserved:'green', collected:'blue', cancelled:'gray', no_show:'red' };
const STATUS_LABEL: Record<string,string> = { reserved:'Active', collected:'Collected', cancelled:'Cancelled', no_show:'No Show' };

export default function OrdersPage() {
  const qc = useQueryClient();
  const [tab, setTab] = useState('reserved');

  const { data: store } = useQuery({ queryKey:['store'], queryFn:()=>storeApi.mine().then(r=>r.data) });
  const { data: orders=[], isLoading } = useQuery({
    queryKey: ['orders', store?.id, tab],
    queryFn: () => reservationsApi.byStore(store!.id, tab==='all'?undefined:tab).then(r=>r.data),
    enabled: !!store?.id,
    refetchInterval: 30000,
  });

  const collectMut = useMutation({
    mutationFn:(id:string)=>reservationsApi.markCollected(id),
    onSuccess:()=>{ toast.success('Marked as collected ✅'); qc.invalidateQueries({queryKey:['orders']}); },
    onError:(e:any)=>toast.error(e?.response?.data?.message||'Failed'),
  });
  const noShowMut = useMutation({
    mutationFn:(id:string)=>reservationsApi.markNoShow(id),
    onSuccess:()=>{ toast.success('Marked as no-show'); qc.invalidateQueries({queryKey:['orders']}); },
    onError:(e:any)=>toast.error(e?.response?.data?.message||'Failed'),
  });

  const tabs = ['reserved','collected','all'];

  return (
    <div>
      <div className="flex items-center justify-between mb-6">
        <div>
          <h1 className="font-display text-2xl font-bold text-gray-900">Orders</h1>
          <p className="text-sm text-gray-500">{orders.filter((o:any)=>o.status==='reserved').length} active reservations</p>
        </div>
      </div>

      {/* Tabs */}
      <div className="flex gap-2 mb-6 border-b border-gray-200">
        {tabs.map(t => (
          <button key={t} onClick={()=>setTab(t)}
            className={clsx('px-5 py-2.5 text-sm font-bold capitalize transition-all border-b-2 -mb-px',
              tab===t ? 'border-[#ff8c00] text-[#ff8c00]' : 'border-transparent text-gray-500 hover:text-gray-800')}>
            {t==='reserved'?'Active':t==='collected'?'Completed':'All'}
          </button>
        ))}
      </div>

      {isLoading ? <div className="flex justify-center py-20"><Spinner size={32}/></div>
        : orders.length===0 ? <Empty icon="📋" title={tab==='reserved'?'No active orders':'No orders yet'} desc="Orders from customers will appear here"/>
        : (
          <div className="space-y-4">
            {orders.map((o:any) => (
              <Card key={o.id}>
                <div className="flex items-start gap-4">
                  {/* Item image */}
                  <div className="w-16 h-16 rounded-xl overflow-hidden bg-gray-100 flex-shrink-0">
                    {o.listing_image ? <img src={o.listing_image} alt={o.listing_title} className="w-full h-full object-cover"/> : <div className="w-full h-full flex items-center justify-center text-2xl">🍱</div>}
                  </div>
                  {/* Info */}
                  <div className="flex-1 min-w-0">
                    <div className="flex items-start justify-between gap-3 mb-1">
                      <h3 className="font-semibold text-gray-900 truncate">{o.listing_title}</h3>
                      <Badge color={STATUS_COLOR[o.status]||'gray'}>{STATUS_LABEL[o.status]||o.status}</Badge>
                    </div>
                    <div className="flex items-center gap-4 text-sm text-gray-600 mb-2">
                      <span>👤 {o.customer_name}</span>
                      {o.customer_phone && <span>📞 {o.customer_phone}</span>}
                    </div>
                    <div className="flex items-center gap-4 text-sm">
                      <span className="text-[#ff8c00] font-black text-base">RM{Number(o.total_price).toFixed(2)}</span>
                      <span className="text-gray-500">× {o.quantity} item(s)</span>
                      <span className="text-gray-400 text-xs">{new Date(o.reserved_at).toLocaleDateString()}</span>
                    </div>
                  </div>
                </div>

                {/* Actions */}
                {o.status==='reserved' && (
                  <div className="flex gap-3 mt-4 pt-4 border-t border-gray-100">
                    <Btn variant="primary" size="sm" loading={collectMut.isPending} onClick={()=>collectMut.mutate(o.id)}>
                      ✅ Mark Collected
                    </Btn>
                    <Btn variant="danger" size="sm" loading={noShowMut.isPending} onClick={()=>noShowMut.mutate(o.id)}>
                      ⚠️ No Show
                    </Btn>
                  </div>
                )}
              </Card>
            ))}
          </div>
        )}
    </div>
  );
}
