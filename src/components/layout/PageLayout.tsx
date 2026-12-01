'use client';

import React from 'react';

/**
 * Shared page layout primitives so every page follows the same structure:
 *   PageShell > PageHeader > Section (one logical block after another)
 * These only affect layout/styling; they render their children untouched.
 */

export function PageShell({ children, className = '' }: { children: React.ReactNode; className?: string }) {
  return <div className={`space-y-6 pb-12 ${className}`}>{children}</div>;
}

interface PageHeaderProps {
  title: string;
  subtitle?: string;
  icon?: React.ReactNode;
  actions?: React.ReactNode;
}

export function PageHeader({ title, subtitle, icon, actions }: PageHeaderProps) {
  return (
    <header className="relative overflow-hidden rounded-2xl border border-stone-200/80 bg-white p-5 shadow-card sm:p-6">
      {/* soft brand wash */}
      <div className="pointer-events-none absolute inset-x-0 top-0 h-24 bg-gradient-to-b from-brand-50/80 to-transparent" />
      <div className="relative flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div className="flex items-start gap-3.5">
          {icon && (
            <span className="flex h-11 w-11 flex-shrink-0 items-center justify-center rounded-xl bg-brand-50 text-brand-600 ring-1 ring-inset ring-brand-100">
              {icon}
            </span>
          )}
          <div>
            <h1 className="text-xl font-bold text-stone-900 sm:text-2xl">{title}</h1>
            {subtitle && <p className="mt-1 text-sm text-stone-500">{subtitle}</p>}
          </div>
        </div>
        {actions && <div className="flex flex-col gap-2 sm:flex-row sm:items-center">{actions}</div>}
      </div>
    </header>
  );
}

type Tone = 'default' | 'emerald' | 'blue' | 'amber' | 'rose';

const toneClasses: Record<Tone, string> = {
  default: 'border-stone-200/80 bg-white',
  emerald: 'border-brand-200 bg-brand-50/40',
  blue: 'border-sky-200 bg-sky-50/50',
  amber: 'border-amber-200 bg-amber-50/50',
  rose: 'border-rose-200 bg-rose-50/50',
};

const toneAccent: Record<Tone, string> = {
  default: 'bg-brand-500',
  emerald: 'bg-brand-500',
  blue: 'bg-sky-500',
  amber: 'bg-amber-500',
  rose: 'bg-rose-500',
};

interface SectionProps {
  title?: string;
  subtitle?: string;
  icon?: React.ReactNode;
  actions?: React.ReactNode;
  children?: React.ReactNode;
  tone?: Tone;
  className?: string;
  /** Body padding classes. Pass '' for content that manages its own padding (e.g. full-width tables). */
  bodyClassName?: string;
}

export function Section({
  title,
  subtitle,
  icon,
  actions,
  children,
  tone = 'default',
  className = '',
  bodyClassName = 'p-5',
}: SectionProps) {
  const hasHeader = Boolean(title || subtitle || actions);
  return (
    <section className={`overflow-hidden rounded-2xl border shadow-card ${toneClasses[tone]} ${className}`}>
      {hasHeader && (
        <div className="relative flex flex-wrap items-center justify-between gap-3 border-b border-stone-200/70 bg-white/70 px-5 py-4 backdrop-blur-sm">
          <span className={`absolute inset-y-0 left-0 w-1 ${toneAccent[tone]}`} />
          <div className="flex items-center gap-2.5">
            {icon}
            <div>
              {title && <h2 className="font-bold text-stone-900">{title}</h2>}
              {subtitle && <p className="mt-0.5 text-xs text-stone-500">{subtitle}</p>}
            </div>
          </div>
          {actions && <div className="flex flex-wrap items-center gap-2">{actions}</div>}
        </div>
      )}
      <div className={bodyClassName}>{children}</div>
    </section>
  );
}
