'use client';

import React, { useState } from 'react';
import { useFarm } from '@/context/FarmContext';
import {
  Sprout,
  Calendar,
  Layers,
  HelpCircle,
  Menu,
  MapPin,
} from 'lucide-react';
import { Modal } from '../common/Modal';

interface HeaderProps {
  onMobileMenuToggle?: () => void;
}

export function Header({ onMobileMenuToggle }: HeaderProps) {
  const { selectedFarmId, setSelectedFarmId, farms, currentSeason } = useFarm();
  const [showUnitModal, setShowUnitModal] = useState(false);

  return (
    <header className="sticky top-0 z-30 border-b border-stone-200 bg-white/85 px-4 py-3 backdrop-blur-md sm:px-6 lg:px-8">
      <div className="flex items-center justify-between gap-3">
        {/* Left: mobile toggle + brand + farm switcher */}
        <div className="flex min-w-0 items-center gap-3">
          <button onClick={onMobileMenuToggle} className="btn-icon md:hidden" aria-label="Open menu">
            <Menu className="h-5 w-5" />
          </button>

          <div className="flex items-center gap-2.5">
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-brand-sheen text-white shadow-sm shadow-brand-700/30">
              <Sprout className="h-5 w-5" />
            </div>
            <div className="hidden sm:block">
              <div className="flex items-center gap-2">
                <span className="text-base font-bold tracking-tight text-stone-900 lg:text-lg">
                  Kheti Manager
                </span>
                <span className="chip-brand hidden lg:inline-flex">खेती डैशबोर्ड</span>
              </div>
              <p className="text-[11px] text-stone-500">
                Complete Farm Management &amp; Land Ledger
              </p>
            </div>
          </div>

          <div className="mx-1 hidden h-6 w-px bg-stone-200 lg:block" />

          {/* Farm switcher */}
          <div className="flex items-center gap-2">
            <span className="hidden text-xs font-medium text-stone-500 xl:inline-block">
              Active Farm:
            </span>
            <div className="relative">
              <MapPin className="pointer-events-none absolute left-2.5 top-1/2 h-3.5 w-3.5 -translate-y-1/2 text-brand-600" />
              <select
                value={selectedFarmId}
                onChange={(e) => setSelectedFarmId(e.target.value)}
                className="cursor-pointer rounded-xl border border-stone-300 bg-stone-50 py-1.5 pl-8 pr-3 text-xs font-semibold text-stone-800 transition-colors hover:bg-stone-100 focus:border-brand-500 focus:outline-none focus:ring-2 focus:ring-brand-500/30 sm:text-sm"
              >
                <option value="ALL">All Farms (Combined View)</option>
                {farms.map((f) => (
                  <option key={f.id} value={f.id}>
                    {f.name} ({f.totalArea} Acres)
                  </option>
                ))}
              </select>
            </div>
          </div>
        </div>

        {/* Right: season + units guide */}
        <div className="flex flex-shrink-0 items-center gap-2 sm:gap-3">
          <div className="hidden items-center gap-1.5 rounded-xl border border-amber-200 bg-amber-50 px-3 py-1.5 text-xs font-semibold text-amber-900 sm:flex">
            <Calendar className="h-3.5 w-3.5 text-amber-600" />
            <span>
              Season: <strong className="font-bold">{currentSeason}</strong>
            </span>
          </div>

          <button
            onClick={() => setShowUnitModal(true)}
            className="inline-flex items-center gap-1.5 rounded-xl border border-stone-200 bg-stone-50 px-2.5 py-1.5 text-xs font-semibold text-stone-600 transition-colors hover:bg-stone-100 hover:text-brand-700"
            title="Land & Weight Unit Guide"
          >
            <HelpCircle className="h-3.5 w-3.5" />
            <span className="hidden md:inline">Units Guide</span>
          </button>
        </div>
      </div>

      {/* Unit Reference Modal */}
      <Modal
        isOpen={showUnitModal}
        onClose={() => setShowUnitModal(false)}
        title="Agricultural Measurement Units Guide"
        subtitle="Standard conversions used across Kheti Manager"
      >
        <div className="space-y-5 text-sm">
          <div>
            <h4 className="mb-2 flex items-center gap-1.5 font-semibold text-stone-900">
              <Layers className="h-4 w-4 text-brand-600" /> Land Area Conversions
            </h4>
            <div className="grid grid-cols-1 gap-2 text-xs sm:grid-cols-2">
              <div className="rounded-xl border border-stone-200 bg-stone-50 p-3">
                <p className="font-bold text-stone-800">1 Acre (एकड़)</p>
                <p className="mt-1 text-stone-600">43,560 sq ft / 4,047 sq meters</p>
                <p className="mt-0.5 text-stone-500">= 40 Gunthas (Maharashtra/Karnataka)</p>
              </div>
              <div className="rounded-xl border border-stone-200 bg-stone-50 p-3">
                <p className="font-bold text-stone-800">Bigha (बीघा) Equivalence</p>
                <p className="mt-1 text-stone-600">~1.6 Bigha = 1 Acre (M.P. / Rajasthan)</p>
                <p className="mt-0.5 text-stone-500">~1.75 Bigha (UP standard)</p>
              </div>
            </div>
          </div>

          <div className="border-t border-stone-100 pt-4">
            <h4 className="mb-2 flex items-center gap-1.5 font-semibold text-stone-900">
              <Sprout className="h-4 w-4 text-brand-600" /> Harvest &amp; Weight Units
            </h4>
            <div className="grid grid-cols-1 gap-2 text-xs sm:grid-cols-2">
              <div className="rounded-xl border border-stone-200 bg-stone-50 p-3">
                <p className="font-bold text-stone-800">1 Quintal (क्विंटल)</p>
                <p className="mt-1 text-stone-600">= 100 Kilograms (100 kg)</p>
                <p className="mt-0.5 text-stone-500">Standard Mandi market unit</p>
              </div>
              <div className="rounded-xl border border-stone-200 bg-stone-50 p-3">
                <p className="font-bold text-stone-800">1 Maund / Mann (मन)</p>
                <p className="mt-1 text-stone-600">= 40 Kilograms</p>
                <p className="mt-0.5 text-stone-500">2.5 Maund = 1 Quintal</p>
              </div>
            </div>
          </div>
        </div>
      </Modal>
    </header>
  );
}
