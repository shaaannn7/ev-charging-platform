'use client';

import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { MotionConfig } from 'motion/react';
import { useState, type ReactNode } from 'react';
import { SmoothScrollProvider } from '../components/smooth-scroll-provider';

export function Providers({ children }: { children: ReactNode }) {
  const [client] = useState(
    () =>
      new QueryClient({
        defaultOptions: {
          queries: {
            staleTime: 15_000,
            retry: 1,
          },
        },
      }),
  );

  return (
    <MotionConfig reducedMotion="user">
      <SmoothScrollProvider>
        <QueryClientProvider client={client}>{children}</QueryClientProvider>
      </SmoothScrollProvider>
    </MotionConfig>
  );
}
