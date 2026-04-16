// src/app/dashboard/page.tsx
'use client';
import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { AreaChart, Area, BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, PieChart, Pie, Cell, Legend } from 'recharts';
import { analyticsApi, storeApi } from '../../lib/api';
import { StatCard, Card, Badge, Stars, Spinner, Empty } from '../../components/ui';
import clsx from 'clsx';

const PERIODS = [{ v:'7d', l:'7 Days' },{ v:'30d', l:'30 Days' },{ v:'90d', l:'90 Days' }];
const PIE_COLORS = ['#5ea820','#ffd100','#e5e5df','#ef4444'];

const Tip = ({ active, payload, label }: any) => active && payload?.length ? (
  <div className="bg-white border border-gray-100 shadow-lg rounded-xl px-3 py-2 text-xs">
    <p className="font-bold text-gray-700 mb-1">{label}</p>
    {payload.map((p:any) => <p key={p.name} style={{color:p.color}}>{p.name}: {p.name==='revenue'?`RM${Number(p.value).toFixed(2)}`:p.value}</p>)}
  </div>
) : null;

export default function DashboardPage() {
  const [period, setPeriod] = useState('30d');

  const { data: store } = useQuery({ queryKey:['store'], queryFn: () => storeApi.mine().then(r=>r.data) });

  const { data: dash, isLoading } = useQuery({
    queryKey: ['analytics', store?.id, period],
    queryFn: () => analyticsApi.dashboard(store!.id, period).then(r => r.data),
    enabled: !!store?.id,
  });

  const s = dash?.summary ?? {};
  const daily = dash?.daily ?? [];
  const top = dash?.top_listings ?? [];
  const reviews = dash?.recent_reviews ?? [];
  const rs = dash?.reservation_stats ?? {};
  const pieData = [
    { name:'Collected', value:+rs.collected||0 },
    { name:'Pending',   value:+rs.pending||0   },
    { name:'Cancelled', value:+rs.cancelled||0 },
    { name:'No-show',   value:+rs.no_show||0   },
  ].filter(d=>d.value>0);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="font-display text-2xl font-bold text-gray-900">
            {store ? `Welcome, ${store.store_name} 👋` : 'Dashboard'}
          </h1>
          <p className="text-sm text-gray-500 mt-0.5">Here's what's happening with your store</p>
        </div>
        <div className="flex gap-2">
          {PERIODS.map(p => (
            <button key={p.v} onClick={()=>setPeriod(p.v)}
              className={clsx('px-4 py-2 rounded-xl text-sm font-bold transition-all border',
                period===p.v ? 'bg-[#5ea820] text-white border-[#5ea820]' : 'bg-white text-gray-600 border-gray-200 hover:border-[#5ea820]')}>
              {p.l}
            </button>
          ))}
        </div>
      </div>

      {isLoading ? <div className="flex justify-center py-20"><Spinner size={32}/></div> : (
        <>
          {/* Stat cards */}
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
            <StatCard label="Total Revenue"   value={`RM${Number(s.revenue||0).toFixed(2)}`}  sub={`${s.orders||0} orders`}        icon="💰" color="green"/>
            <StatCard label="Items Sold"      value={s.items_sold||0}                          sub={`${s.items_wasted||0} wasted`}  icon="🍱" color="orange"/>
            <StatCard label="Avg Rating"      value={Number(s.rating_avg||0).toFixed(1)}       sub={`${s.rating_count||0} reviews`} icon="⭐" color="yellow"/>
            <StatCard label="No-show Rate"    value={`${s.no_show_rate||0}%`}                 sub={`${s.no_shows||0} no-shows`}    icon="📊" color={+s.no_show_rate>20?'red':'green'}/>
          </div>

          {/* Charts row */}
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            {/* Revenue trend */}
            <Card className="lg:col-span-2">
              <div className="flex items-center justify-between mb-4">
                <h3 className="font-display font-semibold text-gray-900">Revenue Trend</h3>
                <Badge color="green">{period}</Badge>
              </div>
              <ResponsiveContainer width="100%" height={200}>
                <AreaChart data={daily} margin={{top:5,right:5,bottom:0,left:-20}}>
                  <defs>
                    <linearGradient id="gGrad" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%"  stopColor="#5ea820" stopOpacity={0.15}/>
                      <stop offset="95%" stopColor="#5ea820" stopOpacity={0}/>
                    </linearGradient>
                  </defs>
                  <CartesianGrid strokeDasharray="3 3" stroke="#f0f0ea"/>
                  <XAxis dataKey="date" tick={{fontSize:10}} tickFormatter={(v:string)=>v.slice(5)}/>
                  <YAxis tick={{fontSize:10}} tickFormatter={(v:number)=>`RM${v}`}/>
                  <Tooltip content={<Tip/>}/>
                  <Area type="monotone" dataKey="revenue" name="revenue" stroke="#5ea820" strokeWidth={2.5} fill="url(#gGrad)" dot={false}/>
                </AreaChart>
              </ResponsiveContainer>
            </Card>

            {/* Pie */}
            {pieData.length > 0 && (
              <Card>
                <h3 className="font-display font-semibold text-gray-900 mb-4">Order Status</h3>
                <ResponsiveContainer width="100%" height={200}>
                  <PieChart>
                    <Pie data={pieData} cx="50%" cy="50%" innerRadius={50} outerRadius={75} paddingAngle={3} dataKey="value">
                      {pieData.map((_,i) => <Cell key={i} fill={PIE_COLORS[i]}/>)}
                    </Pie>
                    <Tooltip/>
                    <Legend iconType="circle" iconSize={8} wrapperStyle={{fontSize:12}}/>
                  </PieChart>
                </ResponsiveContainer>
              </Card>
            )}
          </div>

          {/* Items sold vs wasted */}
          <Card>
            <h3 className="font-display font-semibold text-gray-900 mb-4">Items Sold vs Wasted</h3>
            <ResponsiveContainer width="100%" height={180}>
              <BarChart data={daily.slice(-14)} margin={{top:5,right:5,bottom:0,left:-20}}>
                <CartesianGrid strokeDasharray="3 3" stroke="#f0f0ea"/>
                <XAxis dataKey="date" tick={{fontSize:10}} tickFormatter={(v:string)=>v.slice(5)}/>
                <YAxis tick={{fontSize:10}}/>
                <Tooltip content={<Tip/>}/>
                <Bar dataKey="items_sold"   name="sold"   fill="#5ea820" radius={[4,4,0,0]}/>
                <Bar dataKey="items_wasted" name="wasted" fill="#ffd100" radius={[4,4,0,0]}/>
                <Legend iconType="circle" iconSize={8} wrapperStyle={{fontSize:12}}/>
              </BarChart>
            </ResponsiveContainer>
          </Card>

          {/* Bottom row */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            {/* Top listings */}
            <Card>
              <h3 className="font-display font-semibold text-gray-900 mb-4">🏆 Top Performing Items</h3>
              {top.length === 0 ? <Empty icon="🏷️" title="No data yet"/> : (
                <div className="space-y-3">
                  {top.map((item:any, i:number) => (
                    <div key={i} className="flex items-center gap-3 p-3 rounded-xl bg-gray-50">
                      <div className={clsx('w-8 h-8 rounded-lg flex items-center justify-center text-sm font-black',
                        i===0?'bg-[#ffd100] text-white':i===1?'bg-gray-300 text-gray-700':'bg-[#f0fae8] text-[#5ea820]')}>
                        {i+1}
                      </div>
                      <div className="flex-1 min-w-0">
                        <p className="font-semibold text-sm text-gray-900 truncate">{item.title}</p>
                        <p className="text-xs text-gray-500">{item.units_sold||0} sold · RM{Number(item.revenue||0).toFixed(2)}</p>
                      </div>
                      <Badge color="green">{item.order_count||0} orders</Badge>
                    </div>
                  ))}
                </div>
              )}
            </Card>

            {/* Recent reviews */}
            <Card>
              <h3 className="font-display font-semibold text-gray-900 mb-4">⭐ Recent Reviews</h3>
              {reviews.length === 0 ? <Empty icon="⭐" title="No reviews yet"/> : (
                <div className="space-y-4 max-h-72 overflow-y-auto pr-1">
                  {reviews.map((r:any) => (
                    <div key={r.id} className="pb-4 border-b border-gray-50 last:border-0">
                      <div className="flex items-center gap-2 mb-1">
                        <div className="w-7 h-7 rounded-full bg-[#d8f3be] flex items-center justify-center text-xs font-black text-[#336a0f]">
                          {r.customer_name?.[0]?.toUpperCase()||'?'}
                        </div>
                        <span className="font-semibold text-sm text-gray-800">{r.customer_name}</span>
                        <span className="ml-auto"><Stars rating={r.rating} size={12}/></span>
                      </div>
                      {r.comment && <p className="text-sm text-gray-600 ml-9">{r.comment}</p>}
                    </div>
                  ))}
                </div>
              )}
            </Card>
          </div>
        </>
      )}
    </div>
  );
}
