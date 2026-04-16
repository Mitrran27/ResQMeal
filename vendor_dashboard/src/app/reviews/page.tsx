// src/app/reviews/page.tsx
'use client';
import { useQuery } from '@tanstack/react-query';
import { reviewsApi, storeApi } from '../../lib/api';
import { Card, Stars, Empty, Spinner } from '../../components/ui';

export default function ReviewsPage() {
  const { data: store } = useQuery({ queryKey:['store'], queryFn:()=>storeApi.mine().then(r=>r.data) });
  const { data: reviews=[], isLoading } = useQuery({
    queryKey: ['reviews', store?.id],
    queryFn: () => reviewsApi.byStore(store!.id).then(r=>r.data),
    enabled: !!store?.id,
  });

  const avg = reviews.length ? (reviews.reduce((s:number,r:any)=>s+r.rating,0)/reviews.length).toFixed(1) : '0.0';
  const dist = [5,4,3,2,1].map(n => ({ n, count: reviews.filter((r:any)=>r.rating===n).length, pct: reviews.length ? Math.round(reviews.filter((r:any)=>r.rating===n).length/reviews.length*100) : 0 }));

  return (
    <div>
      <div className="mb-6">
        <h1 className="font-display text-2xl font-bold text-gray-900">Reviews & Ratings</h1>
        <p className="text-sm text-gray-500">{reviews.length} total reviews</p>
      </div>

      {isLoading ? <div className="flex justify-center py-20"><Spinner size={32}/></div> : (
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Summary */}
          <Card className="flex flex-col items-center justify-center text-center py-8">
            <p className="font-display text-6xl font-black text-[#5ea820] mb-2">{avg}</p>
            <Stars rating={+avg} size={24}/>
            <p className="text-gray-500 text-sm mt-2">{reviews.length} reviews</p>
            <div className="w-full mt-6 space-y-2">
              {dist.map(d => (
                <div key={d.n} className="flex items-center gap-2 text-xs">
                  <span className="text-gray-600 w-3">{d.n}</span>
                  <div className="flex-1 h-2 bg-gray-100 rounded-full overflow-hidden">
                    <div className="h-full bg-[#ffd100] rounded-full transition-all" style={{width:`${d.pct}%`}}/>
                  </div>
                  <span className="text-gray-400 w-6 text-right">{d.count}</span>
                </div>
              ))}
            </div>
          </Card>

          {/* Review list */}
          <div className="lg:col-span-2 space-y-4">
            {reviews.length===0 ? <Empty icon="⭐" title="No reviews yet" desc="Reviews from customers will appear here"/> : reviews.map((r:any) => (
              <Card key={r.id}>
                <div className="flex items-start gap-3">
                  <div className="w-9 h-9 rounded-full bg-[#d8f3be] flex items-center justify-center text-sm font-black text-[#336a0f] flex-shrink-0">
                    {r.customer_name?.[0]?.toUpperCase()||'?'}
                  </div>
                  <div className="flex-1">
                    <div className="flex items-center justify-between mb-1">
                      <span className="font-semibold text-gray-800">{r.customer_name}</span>
                      <div className="flex items-center gap-2">
                        <Stars rating={r.rating} size={13}/>
                        <span className="text-xs text-gray-400">{new Date(r.created_at).toLocaleDateString()}</span>
                      </div>
                    </div>
                    {r.comment && <p className="text-sm text-gray-600 leading-relaxed">{r.comment}</p>}
                  </div>
                </div>
              </Card>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
