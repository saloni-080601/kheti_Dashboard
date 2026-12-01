'use client';

import React, { useState } from 'react';
import './globals.css';
import { FarmProvider } from '@/context/FarmContext';
import { Sidebar } from '@/components/layout/Sidebar';
import { Header } from '@/components/layout/Header';

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  return (
    <html lang="en">
      <head>
        <title>Kheti Manager – Complete Farm Management System</title>
        <meta
          name="description"
          content="Comprehensive farm, land, crop, labour, machinery, irrigation, and financial management for farmers."
        />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
      </head>
      <body className="flex min-h-screen flex-col bg-stone-50 font-sans">
        <FarmProvider>
          <div className="flex min-h-screen flex-1">
            {/* Sidebar */}
            <Sidebar
              isOpen={mobileMenuOpen}
              onClose={() => setMobileMenuOpen(false)}
            />

            {/* Main Content Area */}
            <div className="flex min-w-0 flex-1 flex-col md:pl-64">
              <Header onMobileMenuToggle={() => setMobileMenuOpen(true)} />
              <main className="mx-auto w-full max-w-7xl flex-1 p-4 sm:p-6 lg:p-8">
                {children}
              </main>
            </div>
          </div>
        </FarmProvider>
      </body>
    </html>
  );
}
