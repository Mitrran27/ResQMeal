// src/app/providers.tsx
'use client';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { Toaster } from 'react-hot-toast';
import { useState } from 'react';
export function Providers({ children }: { children: React.ReactNode }) {
  const [qc] = useState(() => new QueryClient({ defaultOptions:{ queries:{ staleTime:30000, retry:1 } } }));
  return (
    <QueryClientProvider client={qc}>
      {children}
      <Toaster position="top-right" toastOptions={{
        style:{ fontFamily:'Nunito,sans-serif', fontWeight:600, fontSize:'14px', borderRadius:'14px' },
        success:{ iconTheme:{ primary:'#5ea820', secondary:'#fff' } },
        error:{ iconTheme:{ primary:'#ef4444', secondary:'#fff' } },
      }}/>
    </QueryClientProvider>
  );
}
