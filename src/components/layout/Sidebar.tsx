'use client';

import React from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  LayoutDashboard,
  MapPin,
  Sprout,
  CalendarCheck,
  Users,
  CircleDollarSign,
  Receipt,
  TrendingUp,
  Bug,
  FlaskConical,
} from 'lucide-react';

interface SidebarProps {
  isOpen?: boolean;
  onClose?: () => void;
}

const navGroups = [
  {
    label: 'Overview',
    items: [
      {
        name: 'Dashboard',
        subtitle: 'Farm overview',
        href: '/',
        icon: LayoutDashboard,
      },
    ],
  },
  {
    label: 'Farm Operations',
    items: [
      {
        name: 'Farms & Fields (Khet)',
        subtitle: 'Farm and land details',
        href: '/farms',
        icon: MapPin,
      },
      {
        name: 'Crop Management',
        subtitle: 'Crop production and sales',
        href: '/crops',
        icon: Sprout,
      },
      {
        name: 'Fertilizer (Khad)',
        subtitle: 'Fertilizer stock and application',
        href: '/fertilizer',
        icon: FlaskConical,
      },
      {
        name: 'Farming Activities',
        subtitle: 'Tasks and field activities',
        href: '/activities',
        icon: CalendarCheck,
      },
      {
        name: 'Spray Log',
        subtitle: 'Crop-wise spray dates and products',
        href: '/sprays',
        icon: Bug,
      },
      {
        name: 'Labour & Wages',
        subtitle: 'Workers and wages',
        href: '/labour',
        icon: Users,
      },
    ],
  },
  {
    label: 'Finance',
    items: [
      {
        name: 'Expenses Tracker',
        subtitle: 'Farm cost tracking',
        href: '/expenses',
        icon: Receipt,
      },
      {
        name: 'Profit & Loss (P&L)',
        subtitle: 'Profit and loss report',
        href: '/pnl',
        icon: TrendingUp,
      },
    ],
  },
];

export function Sidebar({ isOpen, onClose }: SidebarProps) {
  const pathname = usePathname();

  return (
    <>
      {/* Mobile backdrop */}
      {isOpen && (
        <div
          className="fixed inset-0 z-40 bg-stone-900/50 backdrop-blur-sm md:hidden"
          onClick={onClose}
        />
      )}

      <aside
        className={`fixed top-0 bottom-0 left-0 z-40 flex w-64 flex-col border-r border-stone-200 bg-white transition-transform duration-200 ease-in-out md:translate-x-0 ${
          isOpen ? 'translate-x-0' : '-translate-x-full'
        }`}
      >
        {/* Brand */}
        <div className="flex items-center justify-between border-b border-stone-200 p-4">
          <Link href="/" className="flex items-center gap-2.5" onClick={onClose}>
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-brand-sheen text-lg font-black text-white shadow-sm shadow-brand-700/30">
              🌾
            </div>
            <div>
              <h1 className="text-base font-bold leading-none text-stone-900">
                Kheti Manager
              </h1>
              <p className="mt-1 text-[11px] font-medium text-brand-700">
                Farm Management System
              </p>
            </div>
          </Link>
          {onClose && (
            <button onClick={onClose} className="btn-icon md:hidden" aria-label="Close menu">
              ✕
            </button>
          )}
        </div>

        {/* Navigation */}
        <nav className="flex-1 space-y-5 overflow-y-auto px-3 py-4">
          {navGroups.map((group) => (
            <div key={group.label} className="space-y-1">
              <p className="px-3 pb-1 text-[10px] font-bold uppercase tracking-wider text-stone-400">
                {group.label}
              </p>
              {group.items.map((item) => {
                const isActive = pathname === item.href;
                const Icon = item.icon;

                return (
                  <Link
                    key={item.href}
                    href={item.href}
                    onClick={onClose}
                    className={`group flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition-all ${
                      isActive
                        ? 'bg-brand-600 text-white shadow-sm shadow-brand-700/25'
                        : 'text-stone-600 hover:bg-brand-50 hover:text-brand-900'
                    }`}
                  >
                    <span
                      className={`flex h-8 w-8 flex-shrink-0 items-center justify-center rounded-lg transition-colors ${
                        isActive
                          ? 'bg-white/15 text-white'
                          : 'bg-stone-100 text-brand-700 group-hover:bg-brand-100'
                      }`}
                    >
                      <Icon className="h-4 w-4" />
                    </span>
                    <span className="flex min-w-0 flex-1 flex-col leading-tight">
                      <span className="truncate">{item.name}</span>
                      <span
                        className={`truncate text-[10px] font-normal ${
                          isActive ? 'text-brand-50/90' : 'text-stone-400 group-hover:text-brand-700'
                        }`}
                      >
                        {item.subtitle}
                      </span>
                    </span>
                  </Link>
                );
              })}
            </div>
          ))}
        </nav>

        {/* Footer */}
        <div className="border-t border-stone-200 bg-brand-50/60 p-4">
          <div className="flex items-center gap-3">
            <div className="flex h-9 w-9 items-center justify-center rounded-full border border-brand-200 bg-white text-xs font-bold text-brand-700">
              KM
            </div>
            <div className="overflow-hidden">
              <p className="truncate text-xs font-semibold text-stone-800">Kisan Portal</p>
              <p className="truncate text-[10px] text-brand-700">Live farm ledger</p>
            </div>
            <CircleDollarSign className="ml-auto h-4 w-4 flex-shrink-0 text-brand-500" />
          </div>
        </div>
      </aside>
    </>
  );
}
