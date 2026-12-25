import type { Metadata } from 'next';
import { DEFAULT_BRAND_CONFIG } from '@evplatform/brand-config';
import { Providers } from './providers';
import './globals.css';

export const metadata: Metadata = {
  title: `${DEFAULT_BRAND_CONFIG.displayName} Admin`,
  description: 'Operations & moderation console (real database metrics only)',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className="dark">
      <body className="min-h-screen bg-[#090A0C] text-[#F5F6F7] antialiased">
        <Providers>{children}</Providers>
      </body>
    </html>
  );
}
