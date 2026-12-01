'use client';

import React, { FormEvent, useEffect, useMemo, useState } from 'react';
import { useFarm } from '@/context/FarmContext';
import { Bug, Plus, Sprout, ShoppingBag, Pencil, Trash2, Save, X, ChevronDown, ChevronUp } from 'lucide-react';
import { Modal } from '@/components/common/Modal';
import { PageHeader, PageShell, Section } from '@/components/layout/PageLayout';

type PesticideItem = { id: string; farmId: string; name: string; quantity: number; unit: string; unitPrice: number; minStockAlert: number; notes?: string | null; category?: string | null };
type CropOption = { id: string; farmId: string; fieldId?: string; name: string; area?: number; variety?: string | null; field?: { name: string }; fieldSection?: { name: string } | null };
type Purchase = { id: string; purchaseDate: string; quantity: number; unit: string; ratePerUnit: number; totalCost: number; supplier?: string | null; notes?: string | null; inventoryItem: PesticideItem };
type Application = { id: string; applicationDate: string; quantity: number; unit: string; unitPrice: number; totalCost: number; method?: string | null; notes?: string | null; crop: CropOption; inventoryItem: PesticideItem };
type ApplicationHistoryRow = {
  id: string;
  applicationDate: string;
  dateKey: string;
  crop: CropOption;
  title: string;
  quantityText: string;
  totalCost: number;
  applications: { id: string; name: string; quantity: number; unit: string }[];
};
type MixIngredient = { inventoryItemId: string; quantity: number; unit: string; inventoryItem?: PesticideItem | null; doseCost?: number | null };
type CropMix = { id: string; name: string; items: MixIngredient[]; crop: CropOption; totalCostPerAcre?: number | null };
type SprayRecord = {
  id: string;
  cropId: string | null;
  title: string;
  date: string;
  notes?: string | null;
  crop?: CropOption | null;
  field?: { name: string } | null;
};

const today = () => {
  const parts = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata', year: 'numeric', month: '2-digit', day: '2-digit' }).formatToParts(new Date());
  const get = (type: string) => parts.find((part) => part.type === type)?.value || '';
  return `${get('year')}-${get('month')}-${get('day')}`;
};
const inputClass = 'input-field mt-1';
const labelClass = 'label-field';

const englishCropName = (name: string) => {
  if (/cucumber|kheera|खीरा/i.test(name)) return 'Cucumber';
  if (/tomato|टमाटर/i.test(name)) return 'Tomato';
  if (/chilli|chili|मिर्च/i.test(name)) return 'Chilli';
  return name;
};

const PESTICIDE_UNITS = ['Litre', 'ml', 'kg', 'g', 'Packet', 'Bottle'];

type MixRow = { inventoryItemId: string; quantity: string; unit: string };

const emptyMixRow = (): MixRow => ({ inventoryItemId: '', quantity: '', unit: '' });

export default function SpraysPage() {
  const { selectedFarmId, farms } = useFarm();
  const farmId = selectedFarmId !== 'ALL' ? selectedFarmId : farms[0]?.id || '';
  const [items, setItems] = useState<PesticideItem[]>([]);
  const [crops, setCrops] = useState<CropOption[]>([]);
  const [purchases, setPurchases] = useState<Purchase[]>([]);
  const [applications, setApplications] = useState<Application[]>([]);
  const [mixes, setMixes] = useState<CropMix[]>([]);
  const [sprayRecords, setSprayRecords] = useState<SprayRecord[]>([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [tab, setTab] = useState<'stock' | 'applications'>('stock');
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');
  const [editingPurchaseId, setEditingPurchaseId] = useState<string | null>(null);
  const [editingMixId, setEditingMixId] = useState<string | null>(null);
  const [isMixFormOpen, setIsMixFormOpen] = useState(false);
  const [isSavedMixesOpen, setIsSavedMixesOpen] = useState(false);
  const [expandedPurchaseDate, setExpandedPurchaseDate] = useState<string | null>(null);
  const [applyingMix, setApplyingMix] = useState<CropMix | null>(null);
  const [mixApplyDate, setMixApplyDate] = useState(today());
  const [mixCropAreas, setMixCropAreas] = useState<Record<string, string>>({});
  const [editPurchaseForm, setEditPurchaseForm] = useState({ name: '', quantity: '', totalPrice: '', purchaseDate: '', supplier: '', notes: '' });
  const [editingApplication, setEditingApplication] = useState<ApplicationHistoryRow | null>(null);
  const [applicationEditDate, setApplicationEditDate] = useState('');
  const [applicationEditQuantities, setApplicationEditQuantities] = useState<Record<string, string>>({});
  const [purchaseForm, setPurchaseForm] = useState({ purchaseDate: today(), supplier: '', notes: '' });
  const [purchaseRows, setPurchaseRows] = useState([{ inventoryItemId: '__new__', name: '', quantity: '', unit: 'Litre', totalPrice: '' }]);
  const [applicationForm, setApplicationForm] = useState({ cropId: '', pesticideId: '', pesticideQuantity: '', fertilizerId: '', fertilizerQuantity: '', applicationDate: today(), method: 'Foliar spray', notes: '' });
  const [mixForm, setMixForm] = useState({ cropId: '', name: '', pesticides: [emptyMixRow()], fertilizers: [emptyMixRow()] });
  const [showManualForm, setShowManualForm] = useState(false);
  const [manualForm, setManualForm] = useState({ cropId: '', sprayName: '', date: today(), cost: '', notes: '' });
  const [cropFilter, setCropFilter] = useState('ALL');
  const pesticideItems = useMemo(() => items.filter((item) => item.category !== 'FERTILIZER'), [items]);
  const fertilizerItems = useMemo(() => items.filter((item) => item.category === 'FERTILIZER'), [items]);
  const selectedPesticide = items.find((item) => item.id === applicationForm.pesticideId);
  const selectedFertilizer = items.find((item) => item.id === applicationForm.fertilizerId);
  const filledMixRows = [...mixForm.pesticides, ...mixForm.fertilizers].filter((row) => row.inventoryItemId);
  const totalStockValue = useMemo(() => pesticideItems.reduce((sum, item) => sum + item.quantity * item.unitPrice, 0), [pesticideItems]);

  const loadData = async () => {
    if (!farmId) { setLoading(false); return; }
    setLoading(true);
    setError('');
    try {
      const [optionsResponse, purchaseResponse, applicationResponse, mixResponse, activitiesResponse] = await Promise.all([
        fetch(`/api/sprays/options?farmId=${farmId}`),
        fetch(`/api/sprays/purchases?farmId=${farmId}`),
        fetch(`/api/sprays/applications?farmId=${farmId}`),
        fetch(`/api/sprays/combinations?farmId=${farmId}`),
        fetch(`/api/activities?farmId=${selectedFarmId}`),
      ]);
      const [optionsData, purchaseData, applicationData, mixData, activitiesData] = await Promise.all([
        optionsResponse.json(), purchaseResponse.json(), applicationResponse.json(), mixResponse.json(), activitiesResponse.json(),
      ]);
      for (const [response, data] of [[optionsResponse, optionsData], [purchaseResponse, purchaseData], [applicationResponse, applicationData], [mixResponse, mixData]] as const) {
        if (!response.ok) throw new Error(data.error || 'Unable to load spray records.');
      }
      setItems(optionsData.inventoryItems || []);
      setCrops(optionsData.crops || []);
      setPurchases(purchaseData || []);
      setApplications(applicationData || []);
      setMixes(mixData || []);
      setSprayRecords(Array.isArray(activitiesData) ? activitiesData.filter((activity: any) => activity.activityType === 'PESTICIDE') : []);
    } catch (err) { setError(err instanceof Error ? err.message : 'Unable to load spray records.'); }
    finally { setLoading(false); }
  };

  useEffect(() => { loadData(); }, [farmId, selectedFarmId]);

  const submitPurchase = async (event: FormEvent) => {
    event.preventDefault(); setSaving(true); setError(''); setMessage('');
    try {
      const response = await fetch('/api/sprays/purchases', {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ farmId, ...purchaseForm, entries: purchaseRows.map((row) => ({ ...row, inventoryItemId: row.inventoryItemId === '__new__' ? '' : row.inventoryItemId, ...purchaseForm })) }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'Unable to save pesticide record.');
      setMessage(`${purchaseRows.length} pesticide purchase${purchaseRows.length === 1 ? '' : 's'} saved and added to stock.`);
      setPurchaseForm({ purchaseDate: today(), supplier: '', notes: '' });
      setPurchaseRows([{ inventoryItemId: '__new__', name: '', quantity: '', unit: 'Litre', totalPrice: '' }]);
      await loadData();
    } catch (err) { setError(err instanceof Error ? err.message : 'Unable to save pesticide record.'); }
    finally { setSaving(false); }
  };

  const submitApplication = async (event: FormEvent) => {
    event.preventDefault();
    const entries = [
      ...(applicationForm.pesticideId ? [{ inventoryItemId: applicationForm.pesticideId, quantity: Number(applicationForm.pesticideQuantity) }] : []),
      ...(applicationForm.fertilizerId ? [{ inventoryItemId: applicationForm.fertilizerId, quantity: Number(applicationForm.fertilizerQuantity) }] : []),
    ];
    if (!entries.length) { setError('Select at least one pesticide or fertilizer to apply.'); return; }
    if (entries.some((entry) => !Number.isFinite(entry.quantity) || entry.quantity <= 0)) { setError('Enter a positive quantity for each selected item.'); return; }
    setSaving(true); setError(''); setMessage('');
    try {
      const response = await fetch('/api/sprays/applications', {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ cropId: applicationForm.cropId, applicationDate: applicationForm.applicationDate, method: applicationForm.method, notes: applicationForm.notes, entries }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'Unable to save pesticide application.');
      setMessage('Application saved, stock reduced, and crop expense recorded.');
      setApplicationForm((current) => ({ ...current, pesticideId: '', pesticideQuantity: '', fertilizerId: '', fertilizerQuantity: '', applicationDate: today(), notes: '' }));
      await loadData();
    } catch (err) { setError(err instanceof Error ? err.message : 'Unable to save pesticide application.'); }
    finally { setSaving(false); }
  };

  const beginEditPurchase = (purchase: Purchase) => {
    setError(''); setMessage(''); setEditingPurchaseId(purchase.id);
    setEditPurchaseForm({ name: purchase.inventoryItem.name, quantity: String(purchase.quantity), totalPrice: String(purchase.totalCost), purchaseDate: purchase.purchaseDate.slice(0, 10), supplier: purchase.supplier || '', notes: purchase.notes || '' });
  };

  const savePurchaseEdit = async (event: FormEvent, purchase: Purchase) => {
    event.preventDefault(); setSaving(true); setError(''); setMessage('');
    try {
      const response = await fetch(`/api/sprays/purchases/${purchase.id}`, {
        method: 'PATCH', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ ...editPurchaseForm, unit: purchase.unit, totalPrice: Number(editPurchaseForm.totalPrice) }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'Unable to update purchase.');
      setEditingPurchaseId(null); setMessage('Purchase entry updated and stock adjusted.'); await loadData();
    } catch (err) { setError(err instanceof Error ? err.message : 'Unable to update purchase.'); }
    finally { setSaving(false); }
  };

  const deletePurchase = async (purchase: Purchase) => {
    if (!window.confirm(`Delete the ${purchase.quantity} ${purchase.unit} ${purchase.inventoryItem.name} purchase from ${date(purchase.purchaseDate)}? Stock will be adjusted.`)) return;
    setSaving(true); setError(''); setMessage('');
    try {
      const response = await fetch(`/api/sprays/purchases/${purchase.id}`, { method: 'DELETE' });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'Unable to delete purchase.');
      setMessage('Purchase entry deleted and stock adjusted.'); await loadData();
    } catch (err) { setError(err instanceof Error ? err.message : 'Unable to delete purchase.'); }
    finally { setSaving(false); }
  };

  const setMixSection = (section: 'pesticides' | 'fertilizers', updater: (rows: MixRow[]) => MixRow[]) => setMixForm((current) => (
    section === 'pesticides'
      ? { ...current, pesticides: updater(current.pesticides) }
      : { ...current, fertilizers: updater(current.fertilizers) }
  ));

  const updateMixIngredient = (section: 'pesticides' | 'fertilizers', index: number, changes: Partial<MixRow>) => setMixSection(section, (rows) => rows.map((row, rowIndex) => (rowIndex === index ? { ...row, ...changes } : row)));

  const saveMix = async (event: FormEvent) => {
    event.preventDefault(); setSaving(true); setError(''); setMessage('');
    try {
      const response = await fetch(editingMixId ? `/api/sprays/combinations/${editingMixId}` : '/api/sprays/combinations', {
        method: editingMixId ? 'PATCH' : 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ cropId: mixForm.cropId, name: mixForm.name, items: filledMixRows.map((row) => ({ ...row, quantity: Number(row.quantity) })) }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'Unable to save spray combination.');
      setMessage(`Combination ${editingMixId ? 'updated' : 'saved'} for ${cropLabel(data.crop)}.`);
      setEditingMixId(null);
      setIsMixFormOpen(false);
      setMixForm({ cropId: '', name: '', pesticides: [emptyMixRow()], fertilizers: [emptyMixRow()] });
      await loadData();
    } catch (err) { setError(err instanceof Error ? err.message : 'Unable to save spray combination.'); }
    finally { setSaving(false); }
  };

  const beginEditMix = (mix: CropMix) => {
    setEditingMixId(mix.id);
    const toRow = (item: (typeof mix.items)[number]) => ({ inventoryItemId: item.inventoryItemId, quantity: String(item.quantity), unit: item.unit });
    const pesticides = mix.items.filter((item) => item.inventoryItem?.category !== 'FERTILIZER').map(toRow);
    const fertilizers = mix.items.filter((item) => item.inventoryItem?.category === 'FERTILIZER').map(toRow);
    setMixForm({
      cropId: mix.crop.id,
      name: mix.name,
      pesticides: pesticides.length ? pesticides : [emptyMixRow()],
      fertilizers: fertilizers.length ? fertilizers : [emptyMixRow()],
    });
    setError('');
    setMessage('');
    setIsMixFormOpen(true);
  };

  const closeMixForm = () => {
    setIsMixFormOpen(false);
    setEditingMixId(null);
    setMixForm({ cropId: '', name: '', pesticides: [emptyMixRow()], fertilizers: [emptyMixRow()] });
  };

  const renderMixSection = (section: 'pesticides' | 'fertilizers', options: PesticideItem[], title: string, hint: string) => (
    <div className="rounded-xl border border-stone-200 p-4">
      <p className="text-sm font-bold text-stone-800">{title}</p>
      <p className="mb-3 text-xs text-stone-500">{hint}</p>
      <div className="space-y-3">
        {mixForm[section].map((row, index) => {
          const item = items.find((candidate) => candidate.id === row.inventoryItemId);
          const doseUnits = item ? (item.unit.toLowerCase() === 'litre' ? [item.unit, 'ml'] : item.unit.toLowerCase() === 'kg' ? [item.unit, 'g'] : [item.unit]) : [];
          return (
            <div key={index} className="grid items-end gap-3 rounded-xl border border-stone-200 bg-stone-50/60 p-3 sm:grid-cols-[1.5fr_1fr_1fr_auto]">
              <label className={labelClass}>{title}<select value={row.inventoryItemId} onChange={(event) => { const selected = items.find((candidate) => candidate.id === event.target.value); updateMixIngredient(section, index, { inventoryItemId: event.target.value, unit: selected?.unit || '' }); }} className={inputClass}><option value="">Choose item</option>{options.map((stock) => <option key={stock.id} value={stock.id}>{stock.name} · {stock.quantity} {stock.unit} in stock</option>)}</select></label>
              <label className={labelClass}>Dose per Acre<input type="number" min="0.001" step="0.001" value={row.quantity} onChange={(event) => updateMixIngredient(section, index, { quantity: event.target.value })} placeholder="e.g. 200" className={inputClass} /></label>
              <label className={labelClass}>Dose Unit<select disabled={!item} value={row.unit} onChange={(event) => updateMixIngredient(section, index, { unit: event.target.value })} className={inputClass}>{!item && <option value="">Select item first</option>}{doseUnits.map((unit) => <option key={unit} value={unit}>{unit}</option>)}</select></label>
              <button type="button" disabled={mixForm[section].length <= 1} onClick={() => setMixSection(section, (rows) => rows.filter((_, rowIndex) => rowIndex !== index))} className="rounded-xl border border-rose-200 p-2.5 text-rose-700 disabled:opacity-30" aria-label={`Remove ${title.toLowerCase()} from combination`}><Trash2 className="h-4 w-4" /></button>
            </div>
          );
        })}
      </div>
      <button type="button" onClick={() => setMixSection(section, (rows) => [...rows, emptyMixRow()])} className="btn-secondary mt-3"><Plus className="h-4 w-4" />Add {title}</button>
    </div>
  );

  const openApplyMix = (mix: CropMix) => {
    setApplyingMix(mix);
    setMixApplyDate(today());
    setMixCropAreas({});
    setError('');
    setMessage('');
  };

  const applyMix = async () => {
    if (!applyingMix) return;
    const cropApplications = Object.entries(mixCropAreas)
      .filter(([, area]) => area !== '')
      .map(([cropId, area]) => ({ cropId, area: Number(area) }));
    if (!cropApplications.length || cropApplications.some((row) => !Number.isFinite(row.area) || row.area <= 0)) {
      setError('Select at least one crop and enter a valid area for each selected crop.');
      return;
    }
    const mix = applyingMix;
    setSaving(true); setError(''); setMessage('');
    try {
      const response = await fetch(`/api/sprays/combinations/${mix.id}/apply`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ applicationDate: mixApplyDate, cropApplications }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'Unable to apply spray combination.');
      setApplyingMix(null);
      setMessage(`${mix.name} applied to ${cropApplications.length} crop${cropApplications.length === 1 ? '' : 's'}. Stock and crop expenses updated.`);
      await loadData();
    } catch (err) { setError(err instanceof Error ? err.message : 'Unable to apply spray combination.'); }
    finally { setSaving(false); }
  };

  const currency = (value: number) => new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR', maximumFractionDigits: 2 }).format(value || 0);
  const date = (value: string) => new Date(value).toLocaleDateString('en-IN', { timeZone: 'Asia/Kolkata' });
  const cropLabel = (crop: CropOption) => `${englishCropName(crop.name)}${crop.variety ? ` (${crop.variety})` : ''} · ${crop.field?.name || 'Field'}${crop.fieldSection?.name ? ` / ${crop.fieldSection.name}` : ''}`;

  const applicationHistory = useMemo(() => {
    const rows = new Map<string, ApplicationHistoryRow>();
    for (const application of applications) {
      const dateParts = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata', year: 'numeric', month: '2-digit', day: '2-digit' })
        .formatToParts(new Date(application.applicationDate));
      const dateKey = `${dateParts.find((part) => part.type === 'year')?.value}-${dateParts.find((part) => part.type === 'month')?.value}-${dateParts.find((part) => part.type === 'day')?.value}`;
      const mixName = application.method?.startsWith('Combination: ')
        ? application.method.slice('Combination: '.length)
        : null;
      const key = mixName ? `${application.crop.id}:${dateKey}:${mixName}` : application.id;
      const existing = rows.get(key);
      if (existing) {
        existing.totalCost += application.totalCost;
      } else {
        rows.set(key, {
          id: key,
          applicationDate: application.applicationDate,
          dateKey,
          crop: application.crop,
          title: mixName ? mixName : application.inventoryItem.name,
          quantityText: mixName ? '' : `${application.quantity} ${application.unit}${application.method ? ` · ${application.method}` : ''}`,
          totalCost: application.totalCost,
          applications: [{ id: application.id, name: application.inventoryItem.name, quantity: application.quantity, unit: application.unit }],
        });
      }
      if (existing) existing.applications.push({ id: application.id, name: application.inventoryItem.name, quantity: application.quantity, unit: application.unit });
    }
    return Array.from(rows.values()).sort((a, b) => new Date(b.applicationDate).getTime() - new Date(a.applicationDate).getTime());
  }, [applications]);

  const applicationDateGroups = useMemo(() => {
    const groups = new Map<string, ApplicationHistoryRow[]>();
    for (const application of applicationHistory) {
      const group = groups.get(application.dateKey) || [];
      group.push(application);
      groups.set(application.dateKey, group);
    }
    return Array.from(groups.entries()).map(([dateKey, rows]) => ({ dateKey, rows }));
  }, [applicationHistory]);

  const purchaseDateGroups = useMemo(() => {
    const groups = new Map<string, Purchase[]>();
    for (const purchase of purchases) {
      const dateKey = new Intl.DateTimeFormat('en-CA', {
        timeZone: 'Asia/Kolkata', year: 'numeric', month: '2-digit', day: '2-digit',
      }).format(new Date(purchase.purchaseDate));
      const group = groups.get(dateKey) || [];
      group.push(purchase);
      groups.set(dateKey, group);
    }
    return Array.from(groups.entries()).map(([dateKey, rows]) => ({ dateKey, rows }));
  }, [purchases]);

  const visibleSprayRecords = useMemo(() => sprayRecords.filter((record) =>
    (selectedFarmId === 'ALL' || record.crop?.farmId === selectedFarmId) &&
    (cropFilter === 'ALL' || record.cropId === cropFilter)
  ), [sprayRecords, selectedFarmId, cropFilter]);

  const beginEditApplication = (row: ApplicationHistoryRow) => {
    setEditingApplication(row);
    setApplicationEditDate(row.dateKey);
    setApplicationEditQuantities(Object.fromEntries(row.applications.map((application) => [application.id, String(application.quantity)])));
    setError('');
  };

  const saveApplicationEdit = async (event: FormEvent) => {
    event.preventDefault();
    if (!editingApplication) return;
    setSaving(true); setError(''); setMessage('');
    try {
      const response = await fetch('/api/sprays/applications/manage', {
        method: 'PUT', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          applicationDate: applicationEditDate,
          applications: editingApplication.applications.map((application) => ({ id: application.id, quantity: applicationEditQuantities[application.id] })),
        }),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error || 'Unable to update pesticide application.');
      setEditingApplication(null);
      setMessage(`${editingApplication.title} application updated. Stock and expense records were adjusted.`);
      await loadData();
    } catch (err) { setError(err instanceof Error ? err.message : 'Unable to update pesticide application.'); }
    finally { setSaving(false); }
  };

  const deleteApplication = async (row: ApplicationHistoryRow) => {
    if (!window.confirm(`Delete ${row.title} application for ${cropLabel(row.crop)} on ${date(row.applicationDate)}? Stock will be returned.`)) return;
    setSaving(true); setError(''); setMessage('');
    try {
      const response = await fetch('/api/sprays/applications/manage', {
        method: 'DELETE', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ applicationIds: row.applications.map((application) => application.id) }),
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error || 'Unable to delete pesticide application.');
      setMessage(`${row.title} application deleted. Stock was returned and the expense was removed.`);
      await loadData();
    } catch (err) { setError(err instanceof Error ? err.message : 'Unable to delete pesticide application.'); }
    finally { setSaving(false); }
  };

  const addManualSpray = async (event: React.FormEvent) => {
    event.preventDefault();
    const crop = crops.find((item) => item.id === manualForm.cropId);
    if (!crop || !manualForm.sprayName.trim()) {
      setError('Choose a crop and enter a spray name.');
      return;
    }
    setSaving(true);
    setError('');
    try {
      const response = await fetch('/api/activities', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          farmId: crop.farmId,
          fieldId: crop.fieldId || null,
          cropId: crop.id,
          title: manualForm.sprayName.trim(),
          activityType: 'PESTICIDE',
          date: manualForm.date,
          cost: Number(manualForm.cost) || 0,
          status: 'COMPLETED',
          notes: manualForm.notes.trim(),
        }),
      });
      const data = await response.json();
      if (!response.ok) throw new Error(data.error || 'Unable to save spray record.');
      setManualForm((current) => ({ ...current, sprayName: '', cost: '', notes: '' }));
      setShowManualForm(false);
      await loadData();
    } catch (err: any) {
      setError(err.message || 'Unable to save spray record.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <PageShell>
      <PageHeader
        title="Spray Log"
        subtitle="Track pesticide purchases, available stock, combinations, and crop-wise sprays."
        icon={<Bug className="h-6 w-6 text-brand-600" />}
        actions={(
          <div className="rounded-xl border border-brand-100 bg-brand-50 px-4 py-3 text-sm"><span className="text-stone-600">Current stock value</span><p className="font-bold text-brand-800">{currency(totalStockValue)}</p></div>
        )}
      />

      {error && <div className="alert-error">{error}</div>}
      {message && <div className="alert-success">{message}</div>}

      <div className="flex gap-2 rounded-xl bg-stone-100 p-1">
        <button onClick={() => setTab('stock')} className={`flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-semibold ${tab === 'stock' ? 'bg-white text-brand-700 shadow-sm' : 'text-stone-600'}`}><ShoppingBag className="h-4 w-4" /> Stock &amp; Purchases</button>
        <button onClick={() => setTab('applications')} className={`flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-semibold ${tab === 'applications' ? 'bg-white text-brand-700 shadow-sm' : 'text-stone-600'}`}><Sprout className="h-4 w-4" /> Crop Applications</button>
      </div>

      {tab === 'stock' ? <>
        <Section
          title="Record Pesticide Purchase"
          subtitle="Add multiple pesticides from the same purchase and save them together."
          bodyClassName="p-5"
        >
          <form onSubmit={submitPurchase} className="space-y-4">
            <div className="space-y-3">
              {purchaseRows.map((row, index) => {
                const selectedItem = items.find((item) => item.id === row.inventoryItemId);
                const updateRow = (changes: Partial<(typeof purchaseRows)[number]>) => setPurchaseRows((rows) => rows.map((current, rowIndex) => rowIndex === index ? { ...current, ...changes } : current));
                return <div key={index} className="grid items-end gap-3 rounded-xl border border-stone-200 bg-stone-50/70 p-3 sm:grid-cols-2 lg:grid-cols-6">
                  <label className={labelClass}>Pesticide
                    <select value={row.inventoryItemId} onChange={(event) => {
                      const inventoryItemId = event.target.value;
                      const item = items.find((candidate) => candidate.id === inventoryItemId);
                      updateRow({ inventoryItemId, name: item?.name || '', unit: item?.unit || 'Litre' });
                    }} className={inputClass}><option value="__new__">Add new</option>{pesticideItems.map((item) => <option key={item.id} value={item.id}>{item.name}</option>)}</select>
                  </label>
                  <label className={labelClass}>Name<input required value={row.name} disabled={Boolean(selectedItem)} onChange={(event) => updateRow({ name: event.target.value })} placeholder="e.g. Confidor, Mancozeb" className={inputClass} /></label>
                  <label className={labelClass}>Quantity<input required type="number" min="0.01" step="0.01" value={row.quantity} onChange={(event) => updateRow({ quantity: event.target.value })} className={inputClass} /></label>
                  <label className={labelClass}>Unit<select value={row.unit} disabled={Boolean(selectedItem)} onChange={(event) => updateRow({ unit: event.target.value })} className={inputClass}>{PESTICIDE_UNITS.map((unit) => <option key={unit} value={unit}>{unit}</option>)}</select></label>
                  <label className={labelClass}>Total Price (₹)<input required type="number" min="0" step="0.01" value={row.totalPrice} onChange={(event) => updateRow({ totalPrice: event.target.value })} className={inputClass} /></label>
                  <button type="button" disabled={purchaseRows.length === 1} onClick={() => setPurchaseRows((rows) => rows.filter((_, rowIndex) => rowIndex !== index))} className="rounded-xl border border-rose-200 px-3 py-2.5 text-sm font-semibold text-rose-700 hover:bg-rose-50 disabled:opacity-40">Remove</button>
                </div>;
              })}
              <button type="button" onClick={() => setPurchaseRows((rows) => [...rows, { inventoryItemId: '__new__', name: '', quantity: '', unit: 'Litre', totalPrice: '' }])} className="btn-soft"><Plus className="h-4 w-4" /> Add pesticide</button>
            </div>
            <div className="grid gap-3 sm:grid-cols-3">
              <label className={labelClass}>Purchase Date<input required type="date" value={purchaseForm.purchaseDate} onChange={(event) => setPurchaseForm({ ...purchaseForm, purchaseDate: event.target.value })} className={inputClass} /></label>
              <label className={labelClass}>Purchased From<input value={purchaseForm.supplier} onChange={(event) => setPurchaseForm({ ...purchaseForm, supplier: event.target.value })} placeholder="Shop or supplier" className={inputClass} /></label>
              <label className={labelClass}>Notes (optional)<input value={purchaseForm.notes} onChange={(event) => setPurchaseForm({ ...purchaseForm, notes: event.target.value })} className={inputClass} /></label>
            </div>
            <div className="flex justify-end"><button type="submit" disabled={saving || !farmId} className="btn-primary"><Plus className="h-4 w-4" />{saving ? 'Saving…' : 'Save Purchases'}</button></div>
          </form>
        </Section>

        <Section title="Available Pesticide Stock" actions={<span className="text-sm text-stone-500">{pesticideItems.length} items</span>} bodyClassName="">
          {loading ? <p className="p-8 text-center text-stone-500">Loading stock…</p> : pesticideItems.length === 0 ? <p className="p-8 text-center text-sm text-stone-500">No pesticide in stock yet. Record your first purchase above.</p> : <div className="grid gap-3 p-4 sm:grid-cols-2 lg:grid-cols-3">{pesticideItems.map((item) => <article key={item.id} className="card-interactive p-4"><h3 className="font-bold text-stone-900">{item.name}</h3><p className="mt-2 text-sm text-stone-500">Available stock</p><p className={`text-xl font-bold ${item.quantity <= item.minStockAlert ? 'text-amber-700' : 'text-stone-900'}`}>{item.quantity} {item.unit}</p><p className="mt-1 text-sm text-stone-600">Average cost: {currency(item.unitPrice)} / unit</p>{item.quantity <= item.minStockAlert && <p className="mt-2 text-xs font-semibold text-amber-700">Low stock</p>}</article>)}</div>}
        </Section>

        <Section title="Purchase History" bodyClassName="">
          {loading ? <p className="p-6 text-center text-stone-500">Loading…</p> : purchases.length === 0 ? <p className="p-6 text-center text-sm text-stone-500">Purchases will appear here.</p> : <div className="divide-y divide-stone-100">
            {purchaseDateGroups.map((group) => {
              const isExpanded = expandedPurchaseDate === group.dateKey;
              const dayTotal = group.rows.reduce((sum, purchase) => sum + purchase.totalCost, 0);
              return <div key={group.dateKey}>
                <button type="button" aria-expanded={isExpanded} onClick={() => setExpandedPurchaseDate(isExpanded ? null : group.dateKey)} className="flex w-full items-center justify-between gap-3 bg-white px-4 py-3 text-left hover:bg-stone-50">
                  <span className="font-semibold text-stone-800">{date(group.rows[0].purchaseDate)}</span>
                  <span className="flex items-center gap-2 font-bold text-stone-900">{currency(dayTotal)}{isExpanded ? <ChevronUp className="h-4 w-4 text-stone-500" /> : <ChevronDown className="h-4 w-4 text-stone-500" />}</span>
                </button>
                {isExpanded && <div className="overflow-x-auto border-t border-stone-100 bg-stone-50/60">
                  <table className="w-full min-w-[720px] text-left text-sm">
                    <thead className="table-head border-b border-stone-200"><tr><th className="table-th">Pesticide</th><th className="table-th">Quantity</th><th className="table-th">Supplier</th><th className="table-th text-right">Amount</th><th className="table-th text-right">Actions</th></tr></thead>
                    <tbody className="divide-y divide-stone-100">
                      {group.rows.map((purchase) => editingPurchaseId === purchase.id ? (
                        <tr key={purchase.id}><td colSpan={5} className="p-3"><form onSubmit={(event) => savePurchaseEdit(event, purchase)} className="grid gap-3 rounded-xl bg-white p-3 sm:grid-cols-2 lg:grid-cols-3">
                          <label className={labelClass}>Pesticide Name<input required value={editPurchaseForm.name} onChange={(event) => setEditPurchaseForm({ ...editPurchaseForm, name: event.target.value })} className={inputClass} /></label>
                          <label className={labelClass}>Purchase Date<input required type="date" value={editPurchaseForm.purchaseDate} onChange={(event) => setEditPurchaseForm({ ...editPurchaseForm, purchaseDate: event.target.value })} className={inputClass} /></label>
                          <label className={labelClass}>Quantity ({purchase.unit})<input required type="number" min="0.01" step="0.01" value={editPurchaseForm.quantity} onChange={(event) => setEditPurchaseForm({ ...editPurchaseForm, quantity: event.target.value })} className={inputClass} /></label>
                          <label className={labelClass}>Total Price for This Quantity (₹)<input required type="number" min="0" step="0.01" value={editPurchaseForm.totalPrice} onChange={(event) => setEditPurchaseForm({ ...editPurchaseForm, totalPrice: event.target.value })} className={inputClass} />{Number(editPurchaseForm.quantity) > 0 && Number(editPurchaseForm.totalPrice) >= 0 && editPurchaseForm.totalPrice !== '' && <span className="mt-1 block text-xs text-stone-500">Effective rate: {currency(Number(editPurchaseForm.totalPrice) / Number(editPurchaseForm.quantity))} per {purchase.unit}</span>}</label>
                          <label className={labelClass}>Purchased From<input value={editPurchaseForm.supplier} onChange={(event) => setEditPurchaseForm({ ...editPurchaseForm, supplier: event.target.value })} className={inputClass} /></label>
                          <label className={labelClass}>Notes<input value={editPurchaseForm.notes} onChange={(event) => setEditPurchaseForm({ ...editPurchaseForm, notes: event.target.value })} className={inputClass} /></label>
                          <div className="flex justify-end gap-2 sm:col-span-2 lg:col-span-3"><button type="button" onClick={() => setEditingPurchaseId(null)} className="btn-secondary"><X className="h-4 w-4" />Cancel</button><button type="submit" disabled={saving} className="btn-primary"><Save className="h-4 w-4" />{saving ? 'Saving…' : 'Save Changes'}</button></div>
                        </form></td></tr>
                      ) : <tr key={purchase.id} className="table-row bg-white"><td className="table-td font-medium">{purchase.inventoryItem.name}</td><td className="table-td">{purchase.quantity} {purchase.unit}</td><td className="table-td">{purchase.supplier || 'Supplier not entered'}</td><td className="table-td text-right font-semibold">{currency(purchase.totalCost)}</td><td className="table-td"><div className="flex justify-end gap-2"><button type="button" aria-label="Edit pesticide purchase" onClick={() => beginEditPurchase(purchase)} className="btn-icon"><Pencil className="h-4 w-4" /></button><button type="button" aria-label="Delete pesticide purchase" disabled={saving} onClick={() => deletePurchase(purchase)} className="rounded-lg border border-rose-200 p-2 text-rose-700 hover:bg-rose-100 disabled:opacity-50"><Trash2 className="h-4 w-4" /></button></div></td></tr>)}
                    </tbody>
                  </table>
                </div>}
              </div>;
            })}
          </div>}
        </Section>
      </> : <>
        <Section
          bodyClassName="hidden"
          icon={<span className="flex h-9 w-9 items-center justify-center rounded-xl bg-amber-50 text-amber-600 ring-1 ring-inset ring-amber-100"><Bug className="h-4 w-4" /></span>}
          title="Crop Spray Combination"
          subtitle="Enter each pesticide dose for one acre. When applying, choose crops and acreage; the app multiplies each dose by the selected acres."
          actions={(
            <button type="button" onClick={() => setIsMixFormOpen(true)} className="btn-primary">
              <Plus className="h-4 w-4" /> Create Combination
            </button>
          )}
        />

        <Modal
          isOpen={isMixFormOpen}
          onClose={closeMixForm}
          title={editingMixId ? 'Edit Crop Spray Combination' : 'Create Crop Spray Combination'}
          subtitle="Doses are per acre — applying multiplies them by the acreage you select."
          maxWidth="2xl"
        >
          <form onSubmit={saveMix} className="space-y-4">
            <div className="grid gap-3 sm:grid-cols-2">
              <label className={labelClass}>Crop / Plot<select required value={mixForm.cropId} onChange={(event) => setMixForm({ ...mixForm, cropId: event.target.value })} className={inputClass}><option value="">Select crop and plot</option>{crops.map((crop) => <option key={crop.id} value={crop.id}>{cropLabel(crop)}</option>)}</select></label>
              <label className={labelClass}>Combination Name<input required value={mixForm.name} onChange={(event) => setMixForm({ ...mixForm, name: event.target.value })} placeholder="e.g. Weekly spray mix" className={inputClass} /></label>
            </div>
            {renderMixSection('pesticides', pesticideItems, 'Pesticide', 'Optional — add one or more pesticides.')}
            {renderMixSection('fertilizers', fertilizerItems, 'Fertilizer', 'Optional — add one or more fertilizers.')}
            <p className="text-xs text-stone-500">Add at least two items in total (pesticide and/or fertilizer) to save a combination.</p>
            <div className="flex justify-end gap-2 border-t border-stone-100 pt-4">
              <button type="button" onClick={closeMixForm} className="btn-secondary">Cancel</button>
              <button type="submit" disabled={saving || !farmId || filledMixRows.length < 2 || filledMixRows.some((row) => !row.quantity || !row.unit)} className="btn-primary">{saving ? 'Saving…' : editingMixId ? 'Save Changes' : 'Save Combination'}</button>
            </div>
          </form>
        </Modal>

        <Section
          bodyClassName=""
          icon={<span className="flex h-9 w-9 items-center justify-center rounded-xl bg-brand-50 text-brand-600 ring-1 ring-inset ring-brand-100"><Sprout className="h-4 w-4" /></span>}
          title="Saved Crop Combinations"
          subtitle="Reusable pesticide doses you can apply to any crop."
          actions={(
            <button type="button" aria-label="Toggle saved crop combinations" aria-expanded={isSavedMixesOpen} onClick={() => setIsSavedMixesOpen((open) => !open)} className="btn-secondary">
              {!loading && mixes.length > 0 && <span className="rounded-full bg-stone-200/80 px-2 py-0.5 text-[11px] font-bold text-stone-700">{mixes.length}</span>}
              {isSavedMixesOpen ? 'Hide' : 'View'}
              {isSavedMixesOpen ? <ChevronUp className="h-4 w-4" /> : <ChevronDown className="h-4 w-4" />}
            </button>
          )}
        >
          {isSavedMixesOpen && (loading ? <p className="p-6 text-center text-stone-500">Loading combinations…</p> : mixes.length === 0 ? <p className="p-8 text-center text-sm text-stone-500">Saved combinations will appear here.</p> : <div className="grid gap-3 p-4 md:grid-cols-2">{mixes.map((mix) => <article key={mix.id} className="card-interactive p-4">
            <div className="flex items-start justify-between gap-3"><div><p className="text-xs font-semibold uppercase text-brand-700">{cropLabel(mix.crop)}</p><h3 className="mt-1 font-bold text-stone-900">{mix.name}</h3></div><div className="flex items-center gap-2"><span className="chip-neutral">Saved dose</span><button type="button" aria-label={`Edit ${mix.name}`} onClick={() => beginEditMix(mix)} className="btn-icon"><Pencil className="h-4 w-4" /></button></div></div>
            <ul className="mt-3 space-y-1 text-sm text-stone-700">{mix.items.map((ingredient) => <li key={ingredient.inventoryItemId} className="flex justify-between gap-2"><span>{ingredient.inventoryItem?.name || 'Pesticide unavailable'}</span><span className="text-right"><strong>{ingredient.quantity} {ingredient.unit}</strong><span className="ml-2 text-xs text-stone-500">{ingredient.doseCost == null ? 'Cost unavailable' : currency(ingredient.doseCost)}</span></span></li>)}</ul>
            <div className="mt-3 flex items-center justify-between rounded-lg bg-brand-50 px-3 py-2 text-sm"><span className="font-medium text-stone-600">Estimated combo price · per acre</span><strong className="text-brand-800">{mix.totalCostPerAcre == null ? 'Cost unavailable' : `${currency(mix.totalCostPerAcre)} / acre`}</strong></div>
            <div className="mt-4 flex justify-end border-t border-stone-100 pt-3"><button type="button" disabled={saving || mix.items.some((ingredient) => !ingredient.inventoryItem)} onClick={() => openApplyMix(mix)} className="btn-primary">Apply to Crops</button></div>
          </article>)}</div>)}
        </Section>

        <Section title="Apply Pesticide / Fertilizer to a Crop" bodyClassName="">
          <form onSubmit={submitApplication} className="grid gap-3 p-5 sm:grid-cols-2 lg:grid-cols-3">
            <label className={labelClass}>Crop / Plot<select required value={applicationForm.cropId} onChange={(event) => setApplicationForm({ ...applicationForm, cropId: event.target.value })} className={inputClass}><option value="">Select crop</option>{crops.map((crop) => <option key={crop.id} value={crop.id}>{cropLabel(crop)}</option>)}</select></label>
            <label className={labelClass}>Application Date<input required type="date" value={applicationForm.applicationDate} onChange={(event) => setApplicationForm({ ...applicationForm, applicationDate: event.target.value })} className={inputClass} /></label>
            <label className={labelClass}>Application Method<select value={applicationForm.method} onChange={(event) => setApplicationForm({ ...applicationForm, method: event.target.value })} className={inputClass}><option>Foliar spray</option><option>Soil drench</option><option>Seed treatment</option><option>Other</option></select></label>
            <label className={labelClass}>Pesticide (optional)<select value={applicationForm.pesticideId} onChange={(event) => setApplicationForm({ ...applicationForm, pesticideId: event.target.value, pesticideQuantity: '' })} className={inputClass}><option value="">No pesticide</option>{pesticideItems.map((item) => <option key={item.id} value={item.id}>{item.name} — {item.quantity} {item.unit} available</option>)}</select></label>
            <label className={labelClass}>Pesticide Quantity {selectedPesticide ? `(${selectedPesticide.unit})` : ''}<input type="number" min="0.01" step="0.01" disabled={!selectedPesticide} value={applicationForm.pesticideQuantity} onChange={(event) => setApplicationForm({ ...applicationForm, pesticideQuantity: event.target.value })} placeholder={selectedPesticide ? `Available: ${selectedPesticide.quantity} ${selectedPesticide.unit}` : 'Select a pesticide first'} className={inputClass} />{selectedPesticide && Number(applicationForm.pesticideQuantity) > selectedPesticide.quantity && <span className="mt-1 block text-xs font-medium text-amber-700">This will make stock negative.</span>}</label>
            <label className={labelClass}>Fertilizer (optional)<select value={applicationForm.fertilizerId} onChange={(event) => setApplicationForm({ ...applicationForm, fertilizerId: event.target.value, fertilizerQuantity: '' })} className={inputClass}><option value="">No fertilizer</option>{fertilizerItems.map((item) => <option key={item.id} value={item.id}>{item.name} — {item.quantity} {item.unit} available</option>)}</select></label>
            <label className={labelClass}>Fertilizer Quantity {selectedFertilizer ? `(${selectedFertilizer.unit})` : ''}<input type="number" min="0.01" step="0.01" disabled={!selectedFertilizer} value={applicationForm.fertilizerQuantity} onChange={(event) => setApplicationForm({ ...applicationForm, fertilizerQuantity: event.target.value })} placeholder={selectedFertilizer ? `Available: ${selectedFertilizer.quantity} ${selectedFertilizer.unit}` : 'Select a fertilizer first'} className={inputClass} />{selectedFertilizer && Number(applicationForm.fertilizerQuantity) > selectedFertilizer.quantity && <span className="mt-1 block text-xs font-medium text-amber-700">This will make stock negative.</span>}</label>
            <label className={labelClass}>Notes (optional)<input value={applicationForm.notes} onChange={(event) => setApplicationForm({ ...applicationForm, notes: event.target.value })} className={inputClass} /></label>
            <div className="flex items-end justify-between gap-3"><p className="pb-2 text-sm text-stone-600">Estimated cost: <strong>{currency(Number(applicationForm.pesticideQuantity || 0) * (selectedPesticide?.unitPrice || 0) + Number(applicationForm.fertilizerQuantity || 0) * (selectedFertilizer?.unitPrice || 0))}</strong></p><button type="submit" disabled={saving || !farmId || !crops.length || (!applicationForm.pesticideId && !applicationForm.fertilizerId)} className="btn-primary">{saving ? 'Saving…' : 'Save Application'}</button></div>
          </form>
        </Section>

        <Section title="Crop Application History" bodyClassName="">
          {loading ? <p className="p-6 text-center text-stone-500">Loading…</p> : applicationHistory.length === 0 ? <p className="p-6 text-center text-sm text-stone-500">No pesticide applications recorded yet.</p> : <div>
            <div className="hidden grid-cols-[1fr_4fr_auto_auto] gap-3 border-b border-stone-200 bg-stone-50 px-4 py-2 text-xs font-semibold uppercase text-stone-500 sm:grid"><span>Date</span><span>Crop</span><span>Total Cost</span><span className="text-right">Actions</span></div>
            <div className="divide-y divide-stone-100">
              {applicationDateGroups.map((group) => {
                const dateTotal = group.rows.reduce((sum, row) => sum + row.totalCost, 0);
                return <article key={group.dateKey} className="grid gap-3 p-4 text-sm sm:grid-cols-[1fr_4fr_auto_auto] sm:items-start">
                  <span className="font-semibold">{date(group.rows[0].applicationDate)}</span>
                  <div className="space-y-1">{group.rows.map((row) => <p key={row.id}><strong>{row.title}</strong><span className="mx-1.5 text-stone-400">·</span>{cropLabel(row.crop)}</p>)}</div>
                  <strong>{currency(dateTotal)}</strong>
                  <div className="flex justify-end gap-2">{group.rows.map((row) => <div key={row.id} className="flex gap-1"><button type="button" aria-label={`Edit ${row.title}`} onClick={() => beginEditApplication(row)} className="btn-icon"><Pencil className="h-4 w-4" /></button><button type="button" aria-label={`Delete ${row.title}`} disabled={saving} onClick={() => deleteApplication(row)} className="rounded-lg border border-rose-200 p-2 text-rose-700 hover:bg-rose-100 disabled:opacity-50"><Trash2 className="h-4 w-4" /></button></div>)}</div>
                </article>;
              })}
            </div>
          </div>}
        </Section>

        <Section
          title="Manual Spray Entries"
          subtitle="Quickly log a spray without stock deduction (simple record)."
          bodyClassName=""
          actions={(
            <button type="button" onClick={() => { setError(''); setShowManualForm((value) => !value); }} className="btn-secondary">
              <Plus className="h-4 w-4" /> {showManualForm ? 'Close' : 'Add Spray Record'}
            </button>
          )}
        >
          {showManualForm && (
            <form onSubmit={addManualSpray} className="grid gap-3 border-b border-stone-100 p-5 sm:grid-cols-2">
              <label className={labelClass}>Crop
                <select required value={manualForm.cropId} onChange={(event) => setManualForm({ ...manualForm, cropId: event.target.value })} className="select-field mt-1">
                  <option value="">Select crop</option>
                  {crops.map((crop) => <option key={crop.id} value={crop.id}>{englishCropName(crop.name)}{crop.field?.name ? ` — ${crop.field.name}` : ''}</option>)}
                </select>
              </label>
              <label className={labelClass}>Spray / Product Name
                <input required value={manualForm.sprayName} onChange={(event) => setManualForm({ ...manualForm, sprayName: event.target.value })} placeholder="e.g. insecticide or fungicide" className="input-field mt-1" />
              </label>
              <label className={labelClass}>Spray Date
                <input required type="date" value={manualForm.date} onChange={(event) => setManualForm({ ...manualForm, date: event.target.value })} className="input-field mt-1" />
              </label>
              <label className={labelClass}>Spray Cost (₹, optional)
                <input type="number" min="0" step="0.01" value={manualForm.cost} onChange={(event) => setManualForm({ ...manualForm, cost: event.target.value })} placeholder="Total spray cost" className="input-field mt-1" />
              </label>
              <label className={labelClass}>Notes (optional)
                <input value={manualForm.notes} onChange={(event) => setManualForm({ ...manualForm, notes: event.target.value })} placeholder="Dose, reason, or other details" className="input-field mt-1" />
              </label>
              <div className="flex gap-2 sm:col-span-2 sm:justify-end">
                <button type="button" onClick={() => setShowManualForm(false)} className="btn-secondary">Cancel</button>
                <button type="submit" disabled={saving || crops.length === 0} className="btn-primary">{saving ? 'Saving…' : 'Save Spray Record'}</button>
              </div>
            </form>
          )}
          <div className="flex flex-wrap items-center justify-between gap-2 bg-stone-50 px-4 py-3">
            <p className="text-xs font-semibold uppercase text-stone-500">Spray History</p>
            <div className="flex items-center gap-3">
              <select aria-label="Filter spray history by crop" value={cropFilter} onChange={(event) => setCropFilter(event.target.value)} className="select-field w-auto">
                <option value="ALL">All Crops</option>
                {crops.map((crop) => <option key={crop.id} value={crop.id}>{englishCropName(crop.name)}</option>)}
              </select>
              <span className="text-sm text-stone-500">{visibleSprayRecords.length} records</span>
            </div>
          </div>
          {visibleSprayRecords.length === 0 ? (
            <div className="p-10 text-center">
              <Sprout className="mx-auto mb-3 h-8 w-8 text-brand-500" />
              <p className="font-semibold text-stone-800">No manual spray records yet</p>
              <p className="mt-1 text-sm text-stone-500">Add a spray record to see its date and crop here.</p>
            </div>
          ) : (
            <div className="divide-y divide-stone-100">
              {visibleSprayRecords.map((record) => (
                <article key={record.id} className="grid gap-2 p-5 sm:grid-cols-[150px_1fr_1fr] sm:items-center">
                  <time className="text-sm font-semibold text-stone-600">{date(record.date)}</time>
                  <div>
                    <p className="font-bold text-stone-900">{record.title}</p>
                    {record.notes && <p className="mt-1 text-sm text-stone-500">{record.notes}</p>}
                  </div>
                  <div className="text-sm font-medium text-brand-800">{record.crop ? englishCropName(record.crop.name) : 'Unassigned crop'}</div>
                </article>
              ))}
            </div>
          )}
        </Section>

        <Modal isOpen={!!applyingMix} onClose={() => setApplyingMix(null)} title={`Apply ${applyingMix?.name || 'Combination'}`} subtitle="Dose quantities are multiplied by each selected crop's acreage.">
          {applyingMix && <div className="space-y-4">
            {error && <p className="rounded-lg border border-rose-200 bg-rose-50 p-3 text-sm text-rose-700">{error}</p>}
            <label className={labelClass}>Application Date<input type="date" value={mixApplyDate} onChange={(event) => setMixApplyDate(event.target.value)} className={inputClass} /></label>
            <div className="space-y-2">
              <p className={labelClass}>Select crops and enter acres</p>
              {crops.filter((crop) => crop.farmId === applyingMix.crop.farmId).map((crop) => {
                const selected = Object.prototype.hasOwnProperty.call(mixCropAreas, crop.id);
                return <div key={crop.id} className="flex flex-wrap items-center gap-3 rounded-xl border border-stone-200 p-3">
                  <label className="flex min-w-0 flex-1 items-center gap-2 text-sm font-medium text-stone-800">
                    <input type="checkbox" checked={selected} onChange={(event) => setMixCropAreas((current) => {
                      const next = { ...current };
                      if (event.target.checked) next[crop.id] = String(crop.area || 1);
                      else delete next[crop.id];
                      return next;
                    })} className="h-4 w-4 rounded border-stone-300 text-brand-600" />
                    <span>{cropLabel(crop)}</span>
                  </label>
                  {selected && <label className="w-32 text-xs font-semibold text-stone-600">Acres
                    <input type="number" min="0.01" step="0.01" value={mixCropAreas[crop.id]} onChange={(event) => setMixCropAreas((current) => ({ ...current, [crop.id]: event.target.value }))} className="input-field mt-1" />
                  </label>}
                </div>;
              })}
            </div>
            <p className="text-xs text-stone-500">For example, a 2 litre per-acre dose applied to 1.5 acres uses 3 litre for that crop.</p>
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setApplyingMix(null)} className="btn-secondary">Cancel</button>
              <button type="button" onClick={applyMix} disabled={saving || !Object.keys(mixCropAreas).length || Object.values(mixCropAreas).some((area) => !area || Number(area) <= 0)} className="btn-primary">{saving ? 'Applying…' : 'Apply Combination'}</button>
            </div>
          </div>}
        </Modal>

        <Modal isOpen={!!editingApplication} onClose={() => setEditingApplication(null)} title={`Edit ${editingApplication?.title || 'pesticide application'}`} subtitle="Stock quantity and expense records will be adjusted with this change.">
          {editingApplication && <form onSubmit={saveApplicationEdit} className="space-y-4">
            <label className={labelClass}>Application Date<input required type="date" value={applicationEditDate} onChange={(event) => setApplicationEditDate(event.target.value)} className={inputClass} /></label>
            <div className="space-y-3">
              {editingApplication.applications.map((application) => <label key={application.id} className={`${labelClass} block`}>{application.name} quantity ({application.unit})
                <input required type="number" min="0.001" step="0.001" value={applicationEditQuantities[application.id] || ''} onChange={(event) => setApplicationEditQuantities((current) => ({ ...current, [application.id]: event.target.value }))} className={inputClass} />
              </label>)}
            </div>
            <div className="flex justify-end gap-2"><button type="button" onClick={() => setEditingApplication(null)} className="btn-secondary">Cancel</button><button type="submit" disabled={saving} className="btn-primary">{saving ? 'Saving…' : 'Save Changes'}</button></div>
          </form>}
        </Modal>
      </>}
    </PageShell>
  );
}
