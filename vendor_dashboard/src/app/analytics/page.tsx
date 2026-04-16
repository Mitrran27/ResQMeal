// src/app/analytics/page.tsx
'use client';
import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import {
  AreaChart, Area, BarChart, Bar, LineChart, Line,
  XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Legend,
} from 'recharts';
import { analyticsApi, storeApi } from '../../lib/api';
import { Card, Badge, StatCard, Spinner, Empty } from '../../components/ui';
import clsx from 'clsx';

const PERIODS = [{ v:'7d',l:'7 Days' },{ v:'30d',l:'30 Days' },{ v:'90d',l:'90 Days' }];

const Tip = ({ active, payload, label }: any) =>
  active && payload?.length ? (
    <div className="bg-white border border-gray-100 shadow-lg rounded-xl px-3 py-2 text-xs">
      <p className="font-bold text-gray-700 mb-1">{label}</p>
      {payload.map((p:any) => (
        <p key={p.name} style={{ color: p.color }}>
          {p.name}: {p.name === 'revenue' ? `RM${Number(p.value).toFixed(2)}` : p.value}
        </p>
      ))}
    </div>
  ) : null;

export default function AnalyticsPage() {
  const [period, setPeriod] = useState('30d');

  const { data: store } = useQuery({
    queryKey: ['store'],
    queryFn: () => storeApi.mine().then(r => r.data),
  });

  const { data: dash, isLoading } = useQuery({
    queryKey: ['analytics', store?.id, period],
    queryFn: () => analyticsApi.dashboard(store!.id, period).then(r => r.data),
    enabled: !!store?.id,
  });

  const s       = dash?.summary ?? {};
  const daily   = dash?.daily ?? [];
  const top     = dash?.top_listings ?? [];

  // Compute cumulative revenue for running total line
  const dailyWithCumulative = daily.reduce((acc: any[], d: any, i: number) => {
    const prev = i > 0 ? acc[i-1].cumulative : 0;
    return [...acc, { ...d, cumulative: prev + Number(d.revenue || 0) }];
  }, []);

  const wasteRatio = s.items_sold || s.items_wasted
    ? Math.round((s.items_sold / (Number(s.items_sold) + Number(s.items_wasted))) * 100)
    : 0;

  return (
    <div>
      {/* Header */}
      <div className="flex items-center justify-between mb-6">
        <div>
          <h1 className="font-display text-2xl font-bold text-gray-900">Analytics</h1>
          <p className="text-sm text-gray-500">Deep insights into your store performance</p>
        </div>
        <div className="flex gap-2">
          {PERIODS.map(p => (
            <button key={p.v} onClick={() => setPeriod(p.v)}
              className={clsx('px-4 py-2 rounded-xl text-sm font-bold border transition-all',
                period === p.v
                  ? 'bg-[#5ea820] text-white border-[#5ea820]'
                  : 'bg-white text-gray-600 border-gray-200 hover:border-[#5ea820]')}>
              {p.l}
            </button>
          ))}
        </div>
      </div>

      {isLoading ? (
        <div className="flex justify-center py-24"><Spinner size={36}/></div>
      ) : (
        <div className="space-y-6">
          {/* KPI row */}
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
            <StatCard label="Total Revenue"    value={`RM${Number(s.revenue||0).toFixed(2)}`}    icon="💰" color="green"  sub={`${s.orders||0} orders`}/>
            <StatCard label="Items Rescued"    value={s.items_sold||0}                            icon="♻️" color="orange" sub={`${wasteRatio}% rescue rate`}/>
            <StatCard label="Customers Served" value={s.total_customers||0}                       icon="👥" color="green"  sub="unique customers"/>
            <StatCard label="Active Listings"  value={s.active_listings||0}                       icon="🏷️" color="orange" sub="live right now"/>
          </div>

          {/* Rescue rate highlight */}
          <Card>
            <div className="flex items-center justify-between mb-3">
              <h3 className="font-display font-semibold text-gray-900">🌍 Food Rescue Rate</h3>
              <Badge color={wasteRatio >= 70 ? 'green' : wasteRatio >= 40 ? 'orange' : 'red'}>
                {wasteRatio}% rescued
              </Badge>
            </div>
            <div className="flex items-center gap-4">
              <div className="flex-1 h-4 bg-gray-100 rounded-full overflow-hidden">
                <div
                  className="h-full rounded-full transition-all duration-700"
                  style={{ width: `${wasteRatio}%`, background: 'linear-gradient(90deg,#5ea820,#7cc230)' }}
                />
              </div>
              <div className="text-sm text-gray-600 flex gap-4 flex-shrink-0">
                <span><span className="font-bold text-[#5ea820]">{s.items_sold||0}</span> sold</span>
                <span><span className="font-bold text-[#ffd100]">{s.items_wasted||0}</span> wasted</span>
              </div>
            </div>
            <p className="text-xs text-gray-400 mt-2">
              Every item sold saves approximately 2.5kg of CO₂ emissions. Keep it up! 🌿
            </p>
          </Card>

          {/* Revenue area chart */}
          <Card>
            <div className="flex items-center justify-between mb-4">
              <h3 className="font-display font-semibold text-gray-900">Revenue Over Time</h3>
              <span className="text-xs text-gray-400">Daily revenue + cumulative total</span>
            </div>
            <ResponsiveContainer width="100%" height={220}>
              <AreaChart data={dailyWithCumulative} margin={{ top:5, right:5, bottom:0, left:-15 }}>
                <defs>
                  <linearGradient id="revGrad" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%"  stopColor="#5ea820" stopOpacity={0.15}/>
                    <stop offset="95%" stopColor="#5ea820" stopOpacity={0}/>
                  </linearGradient>
                  <linearGradient id="cumGrad" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%"  stopColor="#ff8c00" stopOpacity={0.1}/>
                    <stop offset="95%" stopColor="#ff8c00" stopOpacity={0}/>
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#f0f0ea"/>
                <XAxis dataKey="date" tick={{ fontSize:10 }} tickFormatter={(v:string) => v.slice(5)}/>
                <YAxis tick={{ fontSize:10 }} tickFormatter={(v:number) => `RM${v}`}/>
                <Tooltip content={<Tip/>}/>
                <Area type="monotone" dataKey="revenue"    name="revenue"    stroke="#5ea820" strokeWidth={2} fill="url(#revGrad)" dot={false}/>
                <Area type="monotone" dataKey="cumulative" name="cumulative" stroke="#ff8c00" strokeWidth={1.5} fill="url(#cumGrad)" dot={false} strokeDasharray="4 2"/>
                <Legend iconType="circle" iconSize={8} wrapperStyle={{ fontSize:11 }}/>
              </AreaChart>
            </ResponsiveContainer>
          </Card>

          {/* Orders + items bar charts */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            <Card>
              <h3 className="font-display font-semibold text-gray-900 mb-4">Daily Orders</h3>
              <ResponsiveContainer width="100%" height={180}>
                <BarChart data={daily.slice(-14)} margin={{ top:5, right:5, bottom:0, left:-20 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#f0f0ea"/>
                  <XAxis dataKey="date" tick={{ fontSize:10 }} tickFormatter={(v:string) => v.slice(5)}/>
                  <YAxis tick={{ fontSize:10 }}/>
                  <Tooltip content={<Tip/>}/>
                  <Bar dataKey="orders" name="orders" fill="#5ea820" radius={[4,4,0,0]}/>
                </BarChart>
              </ResponsiveContainer>
            </Card>

            <Card>
              <h3 className="font-display font-semibold text-gray-900 mb-4">Items: Sold vs Wasted</h3>
              <ResponsiveContainer width="100%" height={180}>
                <BarChart data={daily.slice(-14)} margin={{ top:5, right:5, bottom:0, left:-20 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#f0f0ea"/>
                  <XAxis dataKey="date" tick={{ fontSize:10 }} tickFormatter={(v:string) => v.slice(5)}/>
                  <YAxis tick={{ fontSize:10 }}/>
                  <Tooltip content={<Tip/>}/>
                  <Bar dataKey="items_sold"   name="sold"   fill="#5ea820" radius={[4,4,0,0]}/>
                  <Bar dataKey="items_wasted" name="wasted" fill="#ffd100" radius={[4,4,0,0]}/>
                  <Legend iconType="circle" iconSize={8} wrapperStyle={{ fontSize:11 }}/>
                </BarChart>
              </ResponsiveContainer>
            </Card>
          </div>

          {/* Top listings table */}
          {top.length > 0 && (
            <Card>
              <h3 className="font-display font-semibold text-gray-900 mb-4">🏆 Top Performing Listings</h3>
              <div className="overflow-x-auto">
                <table className="w-full text-sm">
                  <thead>
                    <tr className="text-left text-xs text-gray-500 uppercase tracking-wide border-b border-gray-100">
                      <th className="pb-3 pr-4">#</th>
                      <th className="pb-3 pr-4">Item</th>
                      <th className="pb-3 pr-4 text-right">Orders</th>
                      <th className="pb-3 pr-4 text-right">Units Sold</th>
                      <th className="pb-3 text-right">Revenue</th>
                    </tr>
                  </thead>
                  <tbody>
                    {top.map((item:any, i:number) => (
                      <tr key={i} className="border-b border-gray-50 last:border-0">
                        <td className="py-3 pr-4">
                          <span className={clsx('inline-flex w-7 h-7 rounded-lg items-center justify-center text-xs font-black',
                            i===0?'bg-[#ffd100] text-white':i===1?'bg-gray-200 text-gray-700':i===2?'bg-[#f0fae8] text-[#5ea820]':'text-gray-400')}>
                            {i+1}
                          </span>
                        </td>
                        <td className="py-3 pr-4 font-semibold text-gray-900">{item.title}</td>
                        <td className="py-3 pr-4 text-right text-gray-600">{item.order_count||0}</td>
                        <td className="py-3 pr-4 text-right text-gray-600">{item.units_sold||0}</td>
                        <td className="py-3 text-right font-bold text-[#5ea820]">RM{Number(item.revenue||0).toFixed(2)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </Card>
          )}
        </div>
      )}
    </div>
  );
}
