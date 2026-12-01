'use client';

import React, { useState, useEffect } from 'react';
import { useFarm } from '@/context/FarmContext';
import { StatusBadge } from '@/components/common/Badge';
import { Modal } from '@/components/common/Modal';
import { PageHeader, PageShell, Section } from '@/components/layout/PageLayout';
import {
  CalendarCheck,
  Plus,
  CheckCircle2,
  Clock,
  Layers,
  Sprout,
  Tractor,
  AlertTriangle,
  CheckCircle,
  Filter,
} from 'lucide-react';

export default function ActivitiesPage() {
  const { selectedFarmId } = useFarm();
  const [activities, setActivities] = useState<any[]>([]);
  const [farms, setFarms] = useState<any[]>([]);
  const [fields, setFields] = useState<any[]>([]);
  const [crops, setCrops] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);

  const [statusFilter, setStatusFilter] = useState('ALL');
  const [isModalOpen, setIsModalOpen] = useState(false);

  const [form, setForm] = useState({
    farmId: '',
    fieldId: '',
    cropId: '',
    title: '',
    activityType: 'FERTILIZING',
    date: new Date().toISOString().split('T')[0],
    status: 'PENDING',
    cost: '',
    machineryUsed: '',
    notes: '',
  });

  const [errorMsg, setErrorMsg] = useState('');
  const [successMsg, setSuccessMsg] = useState('');

  const loadData = async () => {
    setLoading(true);
    try {
      const [actRes, farmsRes, fieldsRes, cropsRes] = await Promise.all([
        fetch(`/api/activities?farmId=${selectedFarmId}&status=${statusFilter}`),
        fetch('/api/farms'),
        fetch(`/api/fields?farmId=${selectedFarmId}`),
        fetch(`/api/crops?farmId=${selectedFarmId}`),
      ]);

      if (actRes.ok && farmsRes.ok && fieldsRes.ok && cropsRes.ok) {
        setActivities(await actRes.json());
        const farmsData = await farmsRes.json();
        const fieldsData = await fieldsRes.json();
        const cropsData = await cropsRes.json();

        setFarms(farmsData);
        setFields(fieldsData);
        setCrops(cropsData);

        if (farmsData.length > 0 && !form.farmId) {
          setForm((prev) => ({
            ...prev,
            farmId: farmsData[0].id,
            fieldId: fieldsData[0]?.id || '',
            cropId: cropsData[0]?.id || '',
          }));
        }
      }
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadData();
  }, [selectedFarmId, statusFilter]);

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg('');
    try {
      const res = await fetch('/api/activities', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(form),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to schedule activity');

      setSuccessMsg('Farming activity scheduled successfully!');
      setIsModalOpen(false);
      setForm({
        farmId: farms[0]?.id || '',
        fieldId: fields[0]?.id || '',
        cropId: crops[0]?.id || '',
        title: '',
        activityType: 'FERTILIZING',
        date: new Date().toISOString().split('T')[0],
        status: 'PENDING',
        cost: '',
        machineryUsed: '',
        notes: '',
      });
      await loadData();
    } catch (err: any) {
      setErrorMsg(err.message);
    }
  };

  const handleToggleStatus = async (activity: any) => {
    const nextStatus = activity.status === 'COMPLETED' ? 'PENDING' : 'COMPLETED';
    try {
      const res = await fetch('/api/activities', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id: activity.id, status: nextStatus }),
      });
      if (res.ok) {
        setSuccessMsg(`Marked activity as ${nextStatus}!`);
        await loadData();
      }
    } catch (err) {
      console.error(err);
    }
  };

  const availableFields = fields.filter((f) => !form.farmId || f.farmId === form.farmId);
  const availableCrops = crops.filter((c) => !form.fieldId || c.fieldId === form.fieldId);

  return (
    <PageShell>
      <PageHeader
        title="Farming Activities & Tasks · कृषि कार्य व दैनिक डायरी"
        subtitle="Schedule and track ploughing, sowing, spraying, weeding, irrigation, and harvesting."
        actions={(
          <>
            <select
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
              className="select-field w-auto"
            >
              <option value="ALL">All Statuses</option>
              <option value="PENDING">Pending (बाकी कार्य)</option>
              <option value="IN_PROGRESS">In Progress (जारी)</option>
              <option value="COMPLETED">Completed (सम्पन्न)</option>
            </select>

            <button
              onClick={() => {
                setErrorMsg('');
                setIsModalOpen(true);
              }}
              className="btn-primary"
            >
              <Plus className="w-4 h-4" /> Schedule Activity (नया कार्य)
            </button>
          </>
        )}
      />

      {errorMsg && (
        <div className="alert-error">
          <AlertTriangle className="w-5 h-5 flex-shrink-0" />
          <span>{errorMsg}</span>
        </div>
      )}
      {successMsg && (
        <div className="alert-success justify-between">
          <span className="flex items-center gap-2">
            <CheckCircle className="w-4 h-4" /> {successMsg}
          </span>
          <button onClick={() => setSuccessMsg('')} className="text-xs text-stone-500 font-bold">
            ✕
          </button>
        </div>
      )}

      {/* Activities Timeline List */}
      <Section
        title={`${activities.length} Recorded Activities`}
        subtitle="Click checkbox to mark done"
        bodyClassName="divide-y divide-stone-100"
      >
          {activities.length > 0 ? (
            activities.map((act) => {
              const isDone = act.status === 'COMPLETED';

              return (
                <div
                  key={act.id}
                  className={`p-4 sm:p-5 flex items-start sm:items-center justify-between gap-4 transition-colors ${
                    isDone ? 'bg-stone-50/30' : 'hover:bg-amber-50/20'
                  }`}
                >
                  <div className="flex items-start sm:items-center space-x-3.5">
                    <button
                      onClick={() => handleToggleStatus(act)}
                      className={`w-6 h-6 rounded-lg border flex items-center justify-center transition-colors flex-shrink-0 mt-0.5 sm:mt-0 ${
                        isDone
                          ? 'bg-brand-600 border-brand-600 text-white'
                          : 'border-stone-300 hover:border-brand-500 text-transparent'
                      }`}
                    >
                      ✓
                    </button>

                    <div className="space-y-1">
                      <div className="flex items-center space-x-2 flex-wrap">
                        <span
                          className={`font-bold text-sm sm:text-base ${
                            isDone ? 'line-through text-stone-500' : 'text-stone-900'
                          }`}
                        >
                          {act.title}
                        </span>
                        <span className="text-[11px] font-semibold px-2 py-0.5 rounded bg-stone-100 text-stone-700">
                          {act.activityType.replace('_', ' ')}
                        </span>
                      </div>

                      <div className="flex items-center space-x-3 text-xs text-stone-500 flex-wrap gap-y-1">
                        <span className="flex items-center gap-1 font-medium text-stone-700">
                          <Clock className="w-3.5 h-3.5 text-stone-400" />
                          {new Date(act.date).toLocaleDateString('en-IN', {
                            day: 'numeric',
                            month: 'short',
                            year: 'numeric',
                          })}
                        </span>
                        <span>•</span>
                        <span className="flex items-center gap-1">
                          <Layers className="w-3.5 h-3.5 text-stone-400" />
                          {act.field?.name || act.farm?.name}
                        </span>
                        {act.crop && (
                          <>
                            <span>•</span>
                            <span className="flex items-center gap-1 text-brand-800 font-semibold">
                              <Sprout className="w-3.5 h-3.5 text-brand-600" />
                              {act.crop.name}
                            </span>
                          </>
                        )}
                        {act.machineryUsed && (
                          <>
                            <span>•</span>
                            <span className="flex items-center gap-1 text-stone-600">
                              <Tractor className="w-3.5 h-3.5 text-stone-400" />
                              {act.machineryUsed}
                            </span>
                          </>
                        )}
                      </div>

                      {act.notes && (
                        <p className="text-xs text-stone-600 mt-1 italic">
                          &quot;{act.notes}&quot;
                        </p>
                      )}
                    </div>
                  </div>

                  <div className="flex flex-col items-end gap-1.5 flex-shrink-0">
                    <StatusBadge status={act.status} />
                    {act.cost > 0 && (
                      <span className="text-xs font-bold text-stone-900">
                        ₹{act.cost.toLocaleString()}
                      </span>
                    )}
                  </div>
                </div>
              );
            })
          ) : (
            <div className="p-8 text-center text-stone-400 text-sm">
              No activities found for this filter.
            </div>
          )}
      </Section>

      {/* Modal: Add Activity */}
      <Modal
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        title="Schedule Farm Activity (कृषि कार्य जोड़ें)"
        subtitle="Log task details, assigned machinery, and estimated costs"
      >
        <form onSubmit={handleCreate} className="space-y-4">
          <div>
            <label className="label-field">
              Activity Title * (कार्य विवरण)
            </label>
            <input
              type="text"
              required
              placeholder="e.g. Second Urea Top Dressing or Herbicide Spray"
              value={form.title}
              onChange={(e) => setForm({ ...form, title: e.target.value })}
              className="input-field"
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="label-field">
                Activity Category *
              </label>
              <select
                value={form.activityType}
                onChange={(e) => setForm({ ...form, activityType: e.target.value })}
                className="select-field"
              >
                <option value="FERTILIZING">Fertilizing / खाद डालना</option>
                <option value="PESTICIDE">Pesticide / Spray (कीटनाशक छिड़काव)</option>
                <option value="IRRIGATION">Irrigation / सिंचाई</option>
                <option value="WEEDING">Weeding / निंदाई-गुड़ाई</option>
                <option value="SOIL_PREPARATION">Ploughing / खेत की जुताई</option>
                <option value="SOWING">Sowing / बुवाई</option>
                <option value="HARVESTING">Harvesting / कटाई</option>
                <option value="THRESHING">Threshing / गहाई</option>
                <option value="OTHER">Other Farm Operation</option>
              </select>
            </div>

            <div>
              <label className="label-field">
                Scheduled Date *
              </label>
              <input
                type="date"
                required
                value={form.date}
                onChange={(e) => setForm({ ...form, date: e.target.value })}
                className="input-field"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            <div>
              <label className="label-field">
                Farm *
              </label>
              <select
                value={form.farmId}
                onChange={(e) => setForm({ ...form, farmId: e.target.value })}
                className="select-field"
              >
                {farms.map((f) => (
                  <option key={f.id} value={f.id}>
                    {f.name}
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="label-field">
                Field (Khet)
              </label>
              <select
                value={form.fieldId}
                onChange={(e) => setForm({ ...form, fieldId: e.target.value })}
                className="select-field"
              >
                <option value="">Select Field (Optional)</option>
                {availableFields.map((f) => (
                  <option key={f.id} value={f.id}>
                    {f.name}
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="label-field">
                Linked Crop
              </label>
              <select
                value={form.cropId}
                onChange={(e) => setForm({ ...form, cropId: e.target.value })}
                className="select-field"
              >
                <option value="">Select Crop (Optional)</option>
                {availableCrops.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.name}
                  </option>
                ))}
              </select>
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="label-field">
                Cost Incurred (₹)
              </label>
              <input
                type="number"
                placeholder="e.g. 1500"
                value={form.cost}
                onChange={(e) => setForm({ ...form, cost: e.target.value })}
                className="input-field"
              />
            </div>

            <div>
              <label className="label-field">
                Machinery Used
              </label>
              <input
                type="text"
                placeholder="e.g. Mahindra 575 DI + Rotavator"
                value={form.machineryUsed}
                onChange={(e) => setForm({ ...form, machineryUsed: e.target.value })}
                className="input-field"
              />
            </div>
          </div>

          <div>
            <label className="label-field">
              Field Observations / Instructions
            </label>
            <textarea
              rows={2}
              placeholder="Dosage rate, nozzle type, weather remarks..."
              value={form.notes}
              onChange={(e) => setForm({ ...form, notes: e.target.value })}
              className="input-field"
            />
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={() => setIsModalOpen(false)}
              className="btn-secondary"
            >
              Cancel
            </button>
            <button
              type="submit"
              className="btn-primary"
            >
              Save Activity
            </button>
          </div>
        </form>
      </Modal>
    </PageShell>
  );
}
