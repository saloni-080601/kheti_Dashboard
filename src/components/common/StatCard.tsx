import React from 'react';
import { LucideIcon } from 'lucide-react';

interface StatCardProps {
  title: string;
  value: string | number;
  subtitle?: string;
  icon: LucideIcon;
  trend?: string;
  trendType?: 'positive' | 'negative' | 'neutral';
  color?: 'blue' | 'amber' | 'emerald' | 'purple' | 'stone' | 'rose';
}

export function StatCard({
  title,
  value,
  subtitle,
  icon: Icon,
  trend,
  trendType = 'neutral',
  color = 'blue',
}: StatCardProps) {
  // `blue` is kept as the default public prop but now renders the brand green.
  const colorSchemes = {
    blue: 'bg-brand-50 text-brand-600 ring-brand-100',
    amber: 'bg-amber-50 text-amber-600 ring-amber-100',
    emerald: 'bg-brand-50 text-brand-600 ring-brand-100',
    purple: 'bg-purple-50 text-purple-600 ring-purple-100',
    stone: 'bg-stone-100 text-stone-600 ring-stone-200',
    rose: 'bg-rose-50 text-rose-600 ring-rose-100',
  };

  const trendSchemes = {
    positive: 'bg-brand-50 text-brand-700 ring-1 ring-inset ring-brand-200',
    negative: 'bg-rose-50 text-rose-700 ring-1 ring-inset ring-rose-200',
    neutral: 'bg-stone-100 text-stone-600 ring-1 ring-inset ring-stone-200',
  };

  return (
    <div className="card-interactive group p-5">
      <div className="mb-3 flex items-center justify-between">
        <span className="text-xs font-semibold uppercase tracking-wider text-stone-500">
          {title}
        </span>
        <div
          className={`flex h-10 w-10 items-center justify-center rounded-xl ring-1 ring-inset transition-transform group-hover:scale-105 ${colorSchemes[color]}`}
        >
          <Icon className="h-5 w-5" />
        </div>
      </div>

      <div className="flex items-baseline gap-2">
        <span className="text-2xl font-bold tracking-tight text-stone-900">{value}</span>
        {trend && (
          <span className={`rounded-md px-1.5 py-0.5 text-xs font-semibold ${trendSchemes[trendType]}`}>
            {trend}
          </span>
        )}
      </div>

      {subtitle && <p className="mt-1 text-xs text-stone-500">{subtitle}</p>}
    </div>
  );
}
