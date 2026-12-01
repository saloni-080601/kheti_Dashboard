'use client';

import React, { useState, useEffect } from 'react';
import { Modal } from '@/components/common/Modal';
import { Scale, Package, Users, Calendar, AlertCircle, CheckCircle2 } from 'lucide-react';

interface DailyHarvestModalProps {
  isOpen: boolean;
  onClose: () => void;
  crop: any;
  onSuccess: () => void;
}

export function DailyHarvestModal({
  isOpen,
  onClose,
  crop,
  onSuccess,
}: DailyHarvestModalProps) {
  const [harvestDate, setHarvestDate] = useState(new Date().toISOString().split('T')[0]);
  const [quantity, setQuantity] = useState('');
  const [cratesCount, setCratesCount] = useState('');
  const [grade, setGrade] = useState('Grade A');
  const [labourCount, setLabourCount] = useState('');
  const [storageLocation, setStorageLocation] = useState('Farm Packing Yard');
  const [notes, setNotes] = useState('');
  const [loading, setLoading] = useState(false);
  const [errorMsg, setErrorMsg] = useState('');

  useEffect(() => {
    if (isOpen) {
      setHarvestDate(new Date().toISOString().split('T')[0]);
      setQuantity('');
      setCratesCount('');
      setGrade('Grade A');
      setLabourCount('');
      setNotes('');
      setErrorMsg('');
    }
  }, [isOpen]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setErrorMsg('');

    try {
      const res = await fetch('/api/harvest', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          action: 'RECORD_HARVEST',
          cropId: crop?.id,
          fieldId: crop?.fieldId,
          harvestDate,
          quantity: parseFloat(quantity),
          unit: 'Kg',
          grade,
          cratesCount: parseInt(cratesCount, 10) || 0,
          labourCount: parseInt(labourCount, 10) || 0,
          storageLocation,
          notes,
        }),
      });

      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to record harvest picking');

      onSuccess();
      onClose();
    } catch (err: any) {
      setErrorMsg(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <Modal
      isOpen={isOpen}
      onClose={onClose}
      title={`Daily Harvest (तुड़ाई) Entry: ${crop?.name}`}
      subtitle={`Field: ${crop?.field?.name} - Record picking in Kg & Crates`}
    >
      <form onSubmit={handleSubmit} className="space-y-4">
        {errorMsg && (
          <div className="alert-error">
            <AlertCircle className="w-4 h-4 flex-shrink-0" />
            <span>{errorMsg}</span>
          </div>
        )}

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <div>
            <label className="label-field">
              Harvest Date (तुड़ाई तारीख) *
            </label>
            <input
              type="date"
              required
              value={harvestDate}
              onChange={(e) => setHarvestDate(e.target.value)}
              className="input-field"
            />
          </div>

          <div>
            <label className="label-field">
              Grade / Quality (ग्रेड)
            </label>
            <select
              value={grade}
              onChange={(e) => setGrade(e.target.value)}
              className="select-field"
            >
              <option value="Grade A">Grade A (सुपर क्वालिटी - No blemish)</option>
              <option value="Grade B">Grade B (मीडियम)</option>
              <option value="Mixed">Mixed / All Grades</option>
            </select>
          </div>
        </div>

        {/* Quantity & Crates */}
        <div className="p-3.5 bg-brand-50/70 rounded-xl border border-brand-200 space-y-3">
          <div className="flex items-center justify-between">
            <span className="text-xs font-bold text-brand-950 flex items-center gap-1.5">
              <Scale className="w-4 h-4 text-brand-600" />
              Quantity Harvested (वज़न व क्रेट्स)
            </span>
          </div>

          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="label-field">
                Weight in Kg (किलो) *
              </label>
              <input
                type="number"
                step="0.5"
                min="1"
                required
                placeholder="e.g. 450"
                value={quantity}
                onChange={(e) => setQuantity(e.target.value)}
                className="input-field text-base font-black text-brand-900"
              />
            </div>

            <div>
              <label className="label-field">
                Number of Crates (क्रेट्स की संख्या)
              </label>
              <input
                type="number"
                min="0"
                placeholder="e.g. 18"
                value={cratesCount}
                onChange={(e) => setCratesCount(e.target.value)}
                className="input-field text-base font-bold text-stone-900"
              />
            </div>
          </div>
        </div>

        {/* Labour & Storage */}
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <div>
            <label className="label-field">
              Picking Labour Count (तुड़ाई मजदूर)
            </label>
            <input
              type="number"
              min="0"
              placeholder="e.g. 6"
              value={labourCount}
              onChange={(e) => setLabourCount(e.target.value)}
              className="input-field"
            />
          </div>

          <div>
            <label className="label-field">
              Packing / Storage Location
            </label>
            <input
              type="text"
              placeholder="e.g. Farm Shed, Ready for Mandi"
              value={storageLocation}
              onChange={(e) => setStorageLocation(e.target.value)}
              className="input-field"
            />
          </div>
        </div>

        <div>
          <label className="label-field">
            Notes / Fruit Condition
          </label>
          <input
            type="text"
            placeholder="e.g. Good luster, 2nd picking of the season"
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            className="input-field text-xs"
          />
        </div>

        <div className="flex justify-end gap-2 pt-2 border-t border-stone-200">
          <button
            type="button"
            onClick={onClose}
            className="btn-secondary"
          >
            Cancel
          </button>
          <button
            type="submit"
            disabled={loading}
            className="btn-primary"
          >
            <CheckCircle2 className="w-4 h-4" />
            {loading ? 'Recording...' : 'Record Daily Harvest'}
          </button>
        </div>
      </form>
    </Modal>
  );
}
