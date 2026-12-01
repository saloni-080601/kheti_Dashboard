'use client';

import React, { useState, useEffect } from 'react';
import { useFarm } from '@/context/FarmContext';
import { Modal } from '@/components/common/Modal';
import { PageHeader, PageShell, Section } from '@/components/layout/PageLayout';
import {
  Users,
  Plus,
  CalendarCheck,
  CreditCard,
  Phone,
  AlertTriangle,
  CheckCircle,
  Clock,
  Layers,
  Search,
  ChevronUp,
  ChevronDown,
  GripVertical,
  Pencil,
  Trash2,
} from 'lucide-react';

function indiaDateKey(date = new Date()) {
  const parts = Object.fromEntries(new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata', year: 'numeric', month: '2-digit', day: '2-digit' }).formatToParts(date).map((part) => [part.type, part.value]));
  return `${parts.year}-${parts.month}-${parts.day}`;
}

function shiftDateKey(dateKey: string, days: number) {
  const [year, month, day] = dateKey.split('-').map(Number);
  return new Date(Date.UTC(year, month - 1, day + days)).toISOString().slice(0, 10);
}

function daysInMonth(dateKey: string) {
  const [year, month] = dateKey.slice(0, 7).split('-').map(Number);
  return new Date(Date.UTC(year, month, 0)).getUTCDate();
}

function shiftMonthKey(monthKey: string, amount: number) {
  const [year, month] = monthKey.split('-').map(Number);
  return new Date(Date.UTC(year, month - 1 + amount, 1)).toISOString().slice(0, 7);
}

function formatRupees(value: number) {
  const amount = Number(value) || 0;
  return `${amount < 0 ? '-' : ''}₹${Math.abs(amount).toLocaleString('en-IN', { maximumFractionDigits: 2 })}`;
}

export default function LabourPage() {
  const { selectedFarmId } = useFarm();
  const [labourers, setLabourers] = useState<any[]>([]);
  const [farms, setFarms] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [attendanceViewDate, setAttendanceViewDate] = useState(indiaDateKey);
  const [attendanceCalendarMonth, setAttendanceCalendarMonth] = useState(() => indiaDateKey().slice(0, 7));
  const [summaryMonth, setSummaryMonth] = useState(() => indiaDateKey().slice(0, 7));
  const [tableMonth, setTableMonth] = useState(() => indiaDateKey().slice(0, 7));
  const [attendanceCalendarWorkerId, setAttendanceCalendarWorkerId] = useState('');
  const [workerOrder, setWorkerOrder] = useState<string[]>([]);
  const [workerNumbers, setWorkerNumbers] = useState<Record<string, number>>({});
  const [dragWorkerId, setDragWorkerId] = useState('');
  const [dragOverWorkerId, setDragOverWorkerId] = useState('');

  // Modals
  const [isWorkerModalOpen, setIsWorkerModalOpen] = useState(false);
  const [isLogWorkModalOpen, setIsLogWorkModalOpen] = useState(false);
  const [isPaymentModalOpen, setIsPaymentModalOpen] = useState(false);
  const [selectedWorkerForPay, setSelectedWorkerForPay] = useState<any>(null);
  const [editingPaymentId, setEditingPaymentId] = useState('');
  const [attendanceMarkingId, setAttendanceMarkingId] = useState('');

  // Forms
  const [workerForm, setWorkerForm] = useState({
    name: '',
    phone: '',
    workerType: 'DAILY_WAGE',
    dailyWage: '450',
    monthlySalary: '',
    emergencyContact: '',
    notes: '',
  });

  const [logWorkForm, setLogWorkForm] = useState({
    farmId: '',
    date: indiaDateKey(),
  });
  const [attendance, setAttendance] = useState<Record<string, string>>({});
  const [attendanceAlreadyLogged, setAttendanceAlreadyLogged] = useState<Set<string>>(new Set());
  const [loadingAttendance, setLoadingAttendance] = useState(false);
  const [attendanceSearch, setAttendanceSearch] = useState('');
  const [attendanceWorkerOrder, setAttendanceWorkerOrder] = useState<string[]>([]);
  const [attendanceOrderFarmId, setAttendanceOrderFarmId] = useState('');

  const [paymentForm, setPaymentForm] = useState({
    labourerId: '',
    date: new Date().toISOString().split('T')[0],
    amount: '',
    paymentMode: 'CASH',
    notes: '',
  });

  const [errorMsg, setErrorMsg] = useState('');
  const [successMsg, setSuccessMsg] = useState('');

  const getWorkerMonthSummary = (worker: any, monthKey = summaryMonth) => {
    const monthLogs = (worker.logs || []).filter((log: any) => String(log.date).slice(0, 7) === monthKey);
    const monthPayments = (worker.payments || []).filter((payment: any) => String(payment.date).slice(0, 7) === monthKey);
    const earned = monthLogs.reduce((sum: number, log: any) => sum + Number(log.totalEarned || 0), 0);
    const paid = monthPayments.reduce((sum: number, payment: any) => sum + Number(payment.amount || 0), 0);
    // Advance given in earlier months (over-payment) carries forward and reduces this month's due.
    const priorEarned = (worker.logs || []).filter((log: any) => String(log.date).slice(0, 7) < monthKey).reduce((sum: number, log: any) => sum + Number(log.totalEarned || 0), 0);
    const priorPaid = (worker.payments || []).filter((payment: any) => String(payment.date).slice(0, 7) < monthKey).reduce((sum: number, payment: any) => sum + Number(payment.amount || 0), 0);
    const advanceInHand = Math.max(0, priorPaid - priorEarned);
    const daysWorked = monthLogs.reduce((sum: number, log: any) => sum + (log.attendanceStatus === 'PRESENT' ? 1 : log.attendanceStatus === 'HALF_DAY' ? 0.5 : 0), 0);
    return { logs: monthLogs, payments: monthPayments, earned, paid, advanceInHand, pending: Math.max(0, earned - paid - advanceInHand), daysWorked };
  };

  const loadData = async () => {
    setLoading(true);
    try {
      const [labRes, farmsRes] = await Promise.all([
        fetch(`/api/labour?farmId=${selectedFarmId}&attendanceDate=${logWorkForm.date}`),
        fetch('/api/farms'),
      ]);

      if (labRes.ok && farmsRes.ok) {
        const labData = await labRes.json();
        const farmsData = await farmsRes.json();

        setLabourers(labData);
        setAttendanceAlreadyLogged(new Set(labData.filter((worker: any) => worker.attendanceAlreadyLogged).map((worker: any) => worker.id)));
        setFarms(farmsData);

        const attendanceFarmId = selectedFarmId !== 'ALL' ? selectedFarmId : farmsData[0]?.id || '';
        if (attendanceFarmId) setLogWorkForm((prev) => ({ ...prev, farmId: attendanceFarmId }));
        return labData;
      }
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
    return null;
  };

  useEffect(() => {
    loadData();
  }, [selectedFarmId]);

  useEffect(() => {
    try {
      const saved = localStorage.getItem('labourOrder');
      if (saved) {
        const parsed = JSON.parse(saved);
        if (Array.isArray(parsed)) setWorkerOrder(parsed);
      }
    } catch {
      // ignore malformed saved order
    }
    try {
      const savedNumbers = localStorage.getItem('labourNumbers');
      if (savedNumbers) {
        const parsedNumbers = JSON.parse(savedNumbers);
        if (parsedNumbers && typeof parsedNumbers === 'object') setWorkerNumbers(parsedNumbers);
      }
    } catch {
      // ignore malformed saved numbers
    }
  }, []);

  useEffect(() => {
    const storageKey = `attendance-worker-order:${selectedFarmId}`;
    try {
      const storedOrder = window.localStorage.getItem(storageKey);
      const parsedOrder = storedOrder ? JSON.parse(storedOrder) : [];
      setAttendanceWorkerOrder(Array.isArray(parsedOrder) ? parsedOrder.filter((id: unknown): id is string => typeof id === 'string') : []);
    } catch {
      setAttendanceWorkerOrder([]);
    }
    setAttendanceOrderFarmId(selectedFarmId);
  }, [selectedFarmId]);

  useEffect(() => {
    if (attendanceOrderFarmId !== selectedFarmId) return;
    try {
      window.localStorage.setItem(`attendance-worker-order:${selectedFarmId}`, JSON.stringify(attendanceWorkerOrder));
    } catch {
      // Attendance ordering still works for this session if browser storage is unavailable.
    }
  }, [attendanceWorkerOrder, attendanceOrderFarmId, selectedFarmId]);

  useEffect(() => {
    let current = true;
    setLoadingAttendance(true);
    fetch(`/api/labour?farmId=${selectedFarmId}&attendanceDate=${logWorkForm.date}`)
      .then(async (response) => {
        const data = await response.json();
        if (!response.ok) throw new Error(data.error || 'Unable to check attendance for this date.');
        if (current) setAttendanceAlreadyLogged(new Set(data.filter((worker: any) => worker.attendanceAlreadyLogged).map((worker: any) => worker.id)));
      })
      .catch((error) => { if (current) setErrorMsg(error.message || 'Unable to check attendance for this date.'); })
      .finally(() => { if (current) setLoadingAttendance(false); });
    return () => { current = false; };
  }, [selectedFarmId, logWorkForm.date]);

  const handleCreateWorker = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg('');
    try {
      const res = await fetch('/api/labour', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          action: 'CREATE_WORKER',
          ...workerForm,
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to add labourer');

      setSuccessMsg('Labourer registered successfully!');
      setIsWorkerModalOpen(false);
      setWorkerForm({
        name: '',
        phone: '',
        workerType: 'DAILY_WAGE',
        dailyWage: '450',
        monthlySalary: '',
        emergencyContact: '',
        notes: '',
      });
      await loadData();
    } catch (err: any) {
      setErrorMsg(err.message);
    }
  };

  const handleLogWork = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg('');
    const activeLabourers = labourers.filter((worker) => worker.status === 'ACTIVE' && !attendanceAlreadyLogged.has(worker.id));
    const markedLabourers = activeLabourers.filter((worker) => attendance[worker.id]);
    if (!markedLabourers.length) {
      setErrorMsg('Select an attendance status for at least one worker.');
      return;
    }
    try {
      const res = await fetch('/api/labour', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          action: 'LOG_BULK_ATTENDANCE',
          farmId: logWorkForm.farmId || (selectedFarmId !== 'ALL' ? selectedFarmId : farms[0]?.id),
          date: logWorkForm.date,
          attendance: markedLabourers.map((worker) => ({ labourerId: worker.id, status: attendance[worker.id] })),
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to log labour');

      setSuccessMsg(`Attendance saved for ${data.count} worker${data.count === 1 ? '' : 's'}.`);
      setIsLogWorkModalOpen(false);
      setAttendance({});
      await loadData();
    } catch (err: any) {
      setErrorMsg(err.message);
    }
  };

  const handleRecordPayment = async (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg('');
    try {
      const res = await fetch('/api/labour', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          action: editingPaymentId ? 'UPDATE_PAYMENT' : 'RECORD_PAYMENT',
          paymentId: editingPaymentId || undefined,
          labourerId: selectedWorkerForPay.id,
          date: paymentForm.date,
          amount: paymentForm.amount,
          paymentMode: paymentForm.paymentMode,
          notes: paymentForm.notes,
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || (editingPaymentId ? 'Failed to update wage payment' : 'Failed to record wage payment'));

      setSuccessMsg(editingPaymentId ? 'Wage payment updated successfully!' : 'Wage payment recorded successfully!');
      setIsPaymentModalOpen(false);
      setEditingPaymentId('');
      await loadData();
    } catch (err: any) {
      setErrorMsg(err.message);
    }
  };

  const openPaymentForEdit = (worker: any, payment: any) => {
    setSelectedWorkerForPay(worker);
    setEditingPaymentId(payment.id);
    setPaymentForm({
      labourerId: worker.id,
      date: String(payment.date).slice(0, 10),
      amount: String(payment.amount),
      paymentMode: payment.paymentMode || 'CASH',
      notes: payment.notes || '',
    });
    setErrorMsg('');
    setSuccessMsg('');
    setIsPaymentModalOpen(true);
  };

  const handleDeletePayment = async (payment: any) => {
    setErrorMsg('');
    if (!window.confirm(`Delete this ₹${Number(payment.amount).toLocaleString('en-IN')} payment dated ${new Date(payment.date).toLocaleDateString('en-IN')}?`)) return;
    try {
      const res = await fetch('/api/labour', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ action: 'DELETE_PAYMENT', paymentId: payment.id }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to delete wage payment');
      setSuccessMsg('Wage payment deleted successfully!');
      if (editingPaymentId === payment.id) setEditingPaymentId('');
      const fresh = await loadData();
      if (fresh) {
        const updated = fresh.find((worker: any) => worker.id === selectedWorkerForPay?.id);
        if (updated) setSelectedWorkerForPay(updated);
      }
    } catch (err: any) {
      setErrorMsg(err.message);
    }
  };

  const setWorkerAttendance = async (worker: any, existingLog: any, status: 'PRESENT' | 'ABSENT' | 'HALF_DAY') => {
    setErrorMsg('');
    setSuccessMsg('');
    setAttendanceMarkingId(worker.id);
    try {
      const res = existingLog
        ? await fetch('/api/labour', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ action: 'UPDATE_ATTENDANCE', logId: existingLog.id, status }),
          })
        : await fetch('/api/labour', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
              action: 'LOG_BULK_ATTENDANCE',
              farmId: logWorkForm.farmId || (selectedFarmId !== 'ALL' ? selectedFarmId : farms[0]?.id),
              date: attendanceViewDate,
              attendance: [{ labourerId: worker.id, status }],
            }),
          });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Failed to mark attendance.');
      const label = status === 'HALF_DAY' ? 'Half Day' : status === 'PRESENT' ? 'Present' : 'Absent';
      setSuccessMsg(`${worker.name} marked ${label} for ${attendanceViewDate}.`);
      await loadData();
    } catch (err: any) {
      setErrorMsg(err.message || 'Failed to mark attendance.');
    } finally {
      setAttendanceMarkingId('');
    }
  };

  const openWagePayment = (worker: any) => {
    const monthSummary = getWorkerMonthSummary(worker);
    setSelectedWorkerForPay(worker);
    setEditingPaymentId('');
    setPaymentForm({
      labourerId: worker.id,
      date: indiaDateKey(),
      amount: monthSummary.pending > 0 ? monthSummary.pending.toFixed(2) : '',
      paymentMode: 'CASH',
      notes: '',
    });
    setErrorMsg('');
    setIsPaymentModalOpen(true);
  };

  const monthAttendanceRecords = labourers.flatMap((worker) => (worker.logs || []).filter((log: any) => String(log.date).slice(0, 7) === summaryMonth).map((log: any) => ({ ...log, worker })));
  const monthPresentCount = monthAttendanceRecords.filter((record: any) => record.attendanceStatus === 'PRESENT').length;
  const monthAbsentCount = monthAttendanceRecords.filter((record: any) => record.attendanceStatus === 'ABSENT').length;
  const monthHalfDayCount = monthAttendanceRecords.filter((record: any) => record.attendanceStatus === 'HALF_DAY').length;
  const monthWorkersCount = new Set(monthAttendanceRecords.map((record: any) => record.labourerId)).size;
  const monthEarnedTotal = monthAttendanceRecords.reduce((sum: number, record: any) => sum + Number(record.totalEarned || 0), 0);
  const monthPaidTotal = labourers.reduce((sum, worker) => sum + getWorkerMonthSummary(worker).paid, 0);
  const monthPendingTotal = labourers.reduce((sum, worker) => sum + getWorkerMonthSummary(worker).pending, 0);
  const selectedDateRecords = labourers.flatMap((worker) => (worker.logs || []).map((log: any) => ({ ...log, worker })))
    .filter((record: any) => String(record.date).slice(0, 10) === attendanceViewDate)
    .sort((a: any, b: any) => a.worker.name.localeCompare(b.worker.name));
  const dayPresentCount = selectedDateRecords.filter((record: any) => record.attendanceStatus === 'PRESENT').length;
  const dayAbsentCount = selectedDateRecords.filter((record: any) => record.attendanceStatus === 'ABSENT').length;
  const dayHalfDayCount = selectedDateRecords.filter((record: any) => record.attendanceStatus === 'HALF_DAY').length;
  const dayWorkersCount = new Set(selectedDateRecords.map((record: any) => record.labourerId)).size;
  const dayEarnedTotal = selectedDateRecords.reduce((sum: number, record: any) => sum + Number(record.totalEarned || 0), 0);
  const attendanceByWorkerForDate = new Map<string, any>();
  selectedDateRecords.forEach((record: any) => attendanceByWorkerForDate.set(record.labourerId, record));
  const attendanceDateLabel = new Date(`${attendanceViewDate}T12:00:00`).toLocaleDateString('en-IN', { day: 'numeric', month: 'short' });
  const tableMonthShort = new Date(`${tableMonth}-01T12:00:00`).toLocaleDateString('en-IN', { month: 'short' });
  const sortedLabourers = [...labourers].sort((a, b) => {
    const rank = (worker: any) => worker.workerType === 'PERMANENT' ? 0 : Number(worker.dailyWage) === 400 ? 2 : 1;
    return rank(a) - rank(b) || a.name.localeCompare(b.name);
  });
  const baseOrderedLabourers = workerOrder.length
    ? [...sortedLabourers].sort((a, b) => {
        const aIndex = workerOrder.indexOf(a.id);
        const bIndex = workerOrder.indexOf(b.id);
        if (aIndex === -1 && bIndex === -1) return 0;
        if (aIndex === -1) return 1;
        if (bIndex === -1) return -1;
        return aIndex - bIndex;
      })
    : sortedLabourers;
  const effectiveNumbers = new Map<string, number>();
  baseOrderedLabourers.forEach((worker, position) => effectiveNumbers.set(worker.id, workerNumbers[worker.id] ?? position + 1));
  const orderedLabourers = [...baseOrderedLabourers].sort((a, b) => (effectiveNumbers.get(a.id) ?? 0) - (effectiveNumbers.get(b.id) ?? 0));
  const tableEarnedTotal = orderedLabourers.reduce((sum, worker) => sum + getWorkerMonthSummary(worker, tableMonth).earned, 0);
  const tablePaidTotal = orderedLabourers.reduce((sum, worker) => sum + getWorkerMonthSummary(worker, tableMonth).paid, 0);
  const tablePendingTotal = orderedLabourers.reduce((sum, worker) => sum + getWorkerMonthSummary(worker, tableMonth).pending, 0);
  const totalOutstandingDue = orderedLabourers.reduce((sum, worker) => sum + Number(worker.balancePending || 0), 0);
  const moveWorkerTo = (sourceId: string, targetId: string) => {
    if (!sourceId || sourceId === targetId) return;
    const current = baseOrderedLabourers.map((worker) => worker.id);
    const from = current.indexOf(sourceId);
    const to = current.indexOf(targetId);
    if (from === -1 || to === -1) return;
    const next = [...current];
    next.splice(from, 1);
    next.splice(to, 0, sourceId);
    setWorkerOrder(next);
    try {
      localStorage.setItem('labourOrder', JSON.stringify(next));
    } catch {
      // ignore storage failures
    }
  };
  const setWorkerNumber = (workerId: string, rawValue: number) => {
    if (!Number.isFinite(rawValue)) return;
    const value = Math.max(1, Math.round(rawValue));
    const next: Record<string, number> = { ...workerNumbers };
    baseOrderedLabourers.forEach((worker) => {
      if (next[worker.id] === undefined) next[worker.id] = effectiveNumbers.get(worker.id) ?? 1;
    });
    next[workerId] = value;
    setWorkerNumbers(next);
    try {
      localStorage.setItem('labourNumbers', JSON.stringify(next));
    } catch {
      // ignore storage failures
    }
  };
  const [calendarYear, calendarMonthNumber] = attendanceCalendarMonth.split('-').map(Number);
  const calendarMonthDate = new Date(`${attendanceCalendarMonth}-01T12:00:00`);
  const calendarDayCount = new Date(Date.UTC(calendarYear, calendarMonthNumber, 0)).getUTCDate();
  const calendarStartOffset = new Date(Date.UTC(calendarYear, calendarMonthNumber - 1, 1)).getUTCDay();
  const activeAttendanceWorkers = sortedLabourers
    .filter((worker) => worker.status === 'ACTIVE' && !attendanceAlreadyLogged.has(worker.id))
    .sort((a, b) => {
      const aIndex = attendanceWorkerOrder.indexOf(a.id);
      const bIndex = attendanceWorkerOrder.indexOf(b.id);
      if (aIndex === -1 && bIndex === -1) return 0;
      if (aIndex === -1) return 1;
      if (bIndex === -1) return -1;
      return aIndex - bIndex;
    });
  const visibleAttendanceWorkers = activeAttendanceWorkers.filter((worker) => worker.name.toLowerCase().includes(attendanceSearch.trim().toLowerCase()));
  const selectedAttendanceWorkers = activeAttendanceWorkers.filter((worker) => Boolean(attendance[worker.id]));
  const selectedPresentCount = selectedAttendanceWorkers.filter((worker) => attendance[worker.id] === 'PRESENT').length;
  const selectedHalfDayCount = selectedAttendanceWorkers.filter((worker) => attendance[worker.id] === 'HALF_DAY').length;
  const selectedAbsentCount = selectedAttendanceWorkers.filter((worker) => attendance[worker.id] === 'ABSENT').length;
  const selectedAttendanceWage = selectedAttendanceWorkers.reduce((total, worker) => {
    const dailyRate = worker.workerType === 'PERMANENT'
      ? Number(worker.monthlySalary || 0) / daysInMonth(logWorkForm.date)
      : Number(worker.dailyWage || 0);
    const fraction = attendance[worker.id] === 'PRESENT' ? 1 : attendance[worker.id] === 'HALF_DAY' ? 0.5 : 0;
    return total + dailyRate * fraction;
  }, 0);
  const moveAttendanceWorker = (workerId: string, direction: -1 | 1) => {
    const currentIndex = activeAttendanceWorkers.findIndex((worker) => worker.id === workerId);
    const targetWorker = activeAttendanceWorkers[currentIndex + direction];
    if (currentIndex < 0 || !targetWorker) return;
    const nextOrder = Array.from(new Set([...attendanceWorkerOrder, ...sortedLabourers.map((worker) => worker.id)]));
    const from = nextOrder.indexOf(workerId);
    const to = nextOrder.indexOf(targetWorker.id);
    [nextOrder[from], nextOrder[to]] = [nextOrder[to], nextOrder[from]];
    setAttendanceWorkerOrder(nextOrder);
  };

  return (
    <PageShell>
      {/* Top Banner */}
      <PageHeader
        title="Labour & Wage Management"
        subtitle="Track daily attendance, wage logs, pending balances, and pay disbursements."
        actions={(
          <>
            <button
              onClick={() => {
                setErrorMsg('');
                setIsWorkerModalOpen(true);
              }}
              className="btn-secondary text-xs sm:text-sm"
            >
              <Plus className="w-4 h-4" /> Register Worker
            </button>
            <button
              onClick={() => {
                setErrorMsg('');
                setIsLogWorkModalOpen(true);
              }}
              className="btn-primary text-xs sm:text-sm"
            >
              <CalendarCheck className="w-4 h-4" /> Log Daily Work
            </button>
          </>
        )}
      />

       {/* Daily Summary */}
      <Section
        title="Daily Summary"
        subtitle={`Attendance and wage totals for ${new Date(`${attendanceViewDate}T12:00:00`).toLocaleDateString('en-IN', { day: 'numeric', month: 'long', year: 'numeric' })}`}
        bodyClassName=""
        actions={(
          <div className="flex items-center gap-2">
            <button type="button" aria-label="Previous day" onClick={() => setAttendanceViewDate((date) => shiftDateKey(date, -1))} className="rounded-md border border-stone-300 px-2 py-1 text-xs font-semibold text-stone-700 hover:bg-stone-50">←</button>
            <input aria-label="Summary date" type="date" value={attendanceViewDate} onChange={(event) => event.target.value && setAttendanceViewDate(event.target.value)} className="rounded-xl border border-stone-300 bg-white px-3 py-2 text-sm text-stone-800 focus:border-brand-500 focus:outline-none focus:ring-2 focus:ring-brand-500/30" />
            <button type="button" aria-label="Next day" onClick={() => setAttendanceViewDate((date) => shiftDateKey(date, 1))} className="rounded-md border border-stone-300 px-2 py-1 text-xs font-semibold text-stone-700 hover:bg-stone-50">→</button>
          </div>
        )}
      >
        <div className="grid gap-3 p-4 sm:grid-cols-2 xl:grid-cols-5">
          <div className="rounded-xl border border-brand-100 bg-brand-50/70 p-3.5"><div className="flex items-center gap-2 text-brand-700"><Users className="h-4 w-4" /><span className="text-xs font-semibold">Workers Logged</span></div><p className="mt-2 text-2xl font-black text-brand-950">{dayWorkersCount}</p></div>
          <div className="rounded-xl border border-brand-100 bg-brand-50/70 p-3.5"><div className="flex items-center gap-2 text-brand-700"><CalendarCheck className="h-4 w-4" /><span className="text-xs font-semibold">Present</span></div><p className="mt-2 text-2xl font-black text-brand-950">{dayPresentCount}</p></div>
          <div className="rounded-xl border border-amber-100 bg-amber-50/70 p-3.5"><div className="flex items-center gap-2 text-amber-700"><Clock className="h-4 w-4" /><span className="text-xs font-semibold">Half Day</span></div><p className="mt-2 text-2xl font-black text-amber-950">{dayHalfDayCount}</p></div>
          <div className="rounded-xl border border-rose-100 bg-rose-50/70 p-3.5"><div className="flex items-center gap-2 text-rose-700"><AlertTriangle className="h-4 w-4" /><span className="text-xs font-semibold">Absent</span></div><p className="mt-2 text-2xl font-black text-rose-950">{dayAbsentCount}</p></div>
          <div className="rounded-xl border border-violet-100 bg-violet-50/70 p-3.5"><div className="flex items-center gap-2 text-violet-700"><Layers className="h-4 w-4" /><span className="text-xs font-semibold">Day Wage</span></div><p className="mt-2 text-xl font-black text-violet-950">₹{dayEarnedTotal.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</p></div>
        </div>
      </Section>

      
      <Section
        title="Monthly Summary"
        subtitle={`Attendance and wage totals for ${new Date(`${summaryMonth}-01T12:00:00`).toLocaleDateString('en-IN', { month: 'long', year: 'numeric' })}`}
        bodyClassName=""
        actions={(
          <div className="flex items-center gap-2">
            <button type="button" aria-label="Previous month" onClick={() => setSummaryMonth((month) => shiftMonthKey(month, -1))} className="rounded-md border border-stone-300 px-2 py-1 text-xs font-semibold text-stone-700 hover:bg-stone-50">←</button>
            <input aria-label="Summary month" type="month" value={summaryMonth} onChange={(event) => event.target.value && setSummaryMonth(event.target.value)} className="rounded-xl border border-stone-300 bg-white px-3 py-2 text-sm text-stone-800 focus:border-brand-500 focus:outline-none focus:ring-2 focus:ring-brand-500/30" />
            <button type="button" aria-label="Next month" onClick={() => setSummaryMonth((month) => shiftMonthKey(month, 1))} className="rounded-md border border-stone-300 px-2 py-1 text-xs font-semibold text-stone-700 hover:bg-stone-50">→</button>
          </div>
        )}
      >
        <div className="grid gap-3 p-4 sm:grid-cols-2 xl:grid-cols-5">
          <div className="rounded-xl border border-brand-100 bg-brand-50/70 p-3.5"><div className="flex items-center gap-2 text-brand-700"><Users className="h-4 w-4" /><span className="text-xs font-semibold">Workers Logged</span></div><p className="mt-2 text-2xl font-black text-brand-950">{monthWorkersCount}</p></div>
          <div className="rounded-xl border border-brand-100 bg-brand-50/70 p-3.5"><div className="flex items-center gap-2 text-brand-700"><CalendarCheck className="h-4 w-4" /><span className="text-xs font-semibold">Present Days</span></div><p className="mt-2 text-2xl font-black text-brand-950">{monthPresentCount}</p><p className="mt-1 text-[11px] text-brand-800">Half day {monthHalfDayCount} · Absent {monthAbsentCount}</p></div>
          <div className="rounded-xl border border-violet-100 bg-violet-50/70 p-3.5"><div className="flex items-center gap-2 text-violet-700"><Layers className="h-4 w-4" /><span className="text-xs font-semibold">Wages Earned</span></div><p className="mt-2 text-xl font-black text-violet-950">₹{monthEarnedTotal.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</p></div>
          <div className="rounded-xl border border-sky-100 bg-sky-50/70 p-3.5"><div className="flex items-center gap-2 text-sky-700"><CreditCard className="h-4 w-4" /><span className="text-xs font-semibold">Wages Paid</span></div><p className="mt-2 text-xl font-black text-sky-950">₹{monthPaidTotal.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</p></div>
          <div className="rounded-xl border border-amber-100 bg-amber-50/70 p-3.5"><div className="flex items-center gap-2 text-amber-700"><Clock className="h-4 w-4" /><span className="text-xs font-semibold">Pending This Month</span></div><p className="mt-2 text-xl font-black text-amber-950">₹{monthPendingTotal.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</p></div>
        </div>
      </Section>

     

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

      {/* Labour Details Table */}
      <Section
        title="Labour Details"
        subtitle={`Worker roster with ${new Date(`${tableMonth}-01T12:00:00`).toLocaleDateString('en-IN', { month: 'long' })} wage ledger. Type any number in the “No.” column — it stays as entered (duplicates allowed) and the list sorts by it.`}
        bodyClassName=""
        actions={(
          <div className="flex items-center gap-2">
            <button type="button" aria-label="Previous month" onClick={() => setTableMonth((month) => shiftMonthKey(month, -1))} className="rounded-md border border-stone-300 px-2 py-1 text-xs font-semibold text-stone-700 hover:bg-stone-50">←</button>
            <input aria-label="Table month" type="month" value={tableMonth} onChange={(event) => event.target.value && setTableMonth(event.target.value)} className="rounded-xl border border-stone-300 bg-white px-3 py-2 text-sm text-stone-800 focus:border-brand-500 focus:outline-none focus:ring-2 focus:ring-brand-500/30" />
            <button type="button" aria-label="Next month" onClick={() => setTableMonth((month) => shiftMonthKey(month, 1))} className="rounded-md border border-stone-300 px-2 py-1 text-xs font-semibold text-stone-700 hover:bg-stone-50">→</button>
          </div>
        )}
      >
        {sortedLabourers.length === 0 ? (
          <p className="p-8 text-center text-sm text-stone-500">No workers registered yet. Use “Register Worker” to add one.</p>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full min-w-[1140px] text-left text-sm">
              <thead className="table-head border-b border-stone-200">
                <tr>
                  {/* <th className="table-th w-8"><span className="sr-only">Reorder</span></th> */}
                  <th className="table-th w-14 text-center">No.</th>
                  <th className="table-th">Worker</th>
                  {/* <th className="table-th">Wage</th> */}
                  <th className="table-th text-right">To Pay · {tableMonthShort}</th>
                  <th className="table-th text-right">Paid · {tableMonthShort}</th>
                  <th className="table-th text-right">Due This Month</th>
                  <th className="table-th text-right">Total Due</th>
                  <th className="table-th text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-stone-100">
                {orderedLabourers.map((worker) => {
                  const summary = getWorkerMonthSummary(worker, tableMonth);
                  const dayLog = attendanceByWorkerForDate.get(worker.id);
                  const statusLabel = dayLog ? (dayLog.attendanceStatus === 'HALF_DAY' ? 'Half Day' : dayLog.attendanceStatus === 'ABSENT' ? 'Absent' : 'Present') : 'Not marked';
                  return (
                    <React.Fragment key={worker.id}>
                      <tr
                        onDragOver={(event) => {
                          if (dragWorkerId && dragWorkerId !== worker.id) {
                            event.preventDefault();
                            setDragOverWorkerId(worker.id);
                          }
                        }}
                        onDrop={(event) => {
                          event.preventDefault();
                          moveWorkerTo(dragWorkerId, worker.id);
                          setDragWorkerId('');
                          setDragOverWorkerId('');
                        }}
                        className={`table-row align-top transition-colors ${dragWorkerId === worker.id ? 'opacity-40' : ''} ${dragOverWorkerId === worker.id && dragWorkerId !== worker.id ? 'bg-brand-50 ring-2 ring-inset ring-brand-300' : ''}`}
                      >
                        
                        <td className="table-td w-14 align-middle text-center">
                          <input
                            type="number"
                            min={1}
                            defaultValue={effectiveNumbers.get(worker.id) ?? 1}
                            key={`${worker.id}-${effectiveNumbers.get(worker.id) ?? 1}`}
                            onKeyDown={(event) => {
                              if (event.key === 'Enter') (event.target as HTMLInputElement).blur();
                            }}
                            onBlur={(event) => {
                              const parsed = parseInt(event.target.value, 10);
                              const fallback = effectiveNumbers.get(worker.id) ?? 1;
                              if (Number.isNaN(parsed)) {
                                event.target.value = String(fallback);
                                return;
                              }
                              const value = Math.max(1, parsed);
                              event.target.value = String(value);
                              setWorkerNumber(worker.id, value);
                            }}
                            aria-label={`Order number for ${worker.name}`}
                            title="Type the number you want — same numbers are allowed, drag to choose who comes first"
                            className="h-8 w-12 rounded-lg border border-stone-300 bg-white text-center text-sm font-bold text-stone-700 focus:border-brand-500 focus:outline-none focus:ring-2 focus:ring-brand-500/30"
                          />
                        </td>
                        <td className="table-td">
                          <p className="font-semibold text-stone-900">{worker.name}</p>
                          <div className="mt-1 flex flex-wrap items-center gap-1">
                            <span className="rounded bg-brand-50 px-2 py-0.5 text-[11px] font-semibold text-brand-800">{worker.workerType.replace('_', ' ')}</span>
                            {worker.workerType === 'PERMANENT' && <span className="rounded bg-violet-100 px-2 py-0.5 text-[10px] font-bold text-violet-800">MONTHLY</span>}
                            {worker.workerType !== 'PERMANENT' && Number(worker.dailyWage) === 400 && <span className="rounded bg-stone-100 px-2 py-0.5 text-[10px] font-bold text-stone-600">₹400 / DAY</span>}
                          </div>
                          {worker.phone && <p className="mt-1 flex items-center gap-1 text-xs text-stone-500"><Phone className="h-3 w-3 text-stone-400" /> {worker.phone}</p>}
                        </td>
                        {/* <td className="table-td">
                          <span className="font-extrabold text-stone-900">₹{worker.workerType === 'PERMANENT' ? Number(worker.monthlySalary || 0).toLocaleString('en-IN') : Number(worker.dailyWage).toLocaleString('en-IN')}</span>
                          <span className="block text-xs text-stone-500">{worker.workerType === 'PERMANENT' ? '/ month' : '/ day (8 hrs)'}</span>
                        </td> */}
                        <td className="table-td text-right">
                          <span className="font-bold text-violet-700">₹{summary.earned.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</span>
                          <span className="block text-xs text-stone-500">{summary.daysWorked} days worked</span>
                        </td>
                        <td className="table-td text-right font-bold text-sky-700">₹{summary.paid.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</td>
                        <td className="table-td text-right font-extrabold text-amber-800">
                          ₹{summary.pending.toLocaleString('en-IN', { maximumFractionDigits: 2 })}
                          {summary.advanceInHand > 0 && <span className="block text-[11px] font-semibold text-emerald-600">Advance {formatRupees(summary.advanceInHand)} applied</span>}
                        </td>
                        <td className={`table-td text-right font-extrabold ${Number(worker.balancePending || 0) < 0 ? 'text-emerald-700' : 'text-rose-700'}`}>
                          {formatRupees(Number(worker.balancePending || 0))}
                          {Number(worker.balancePending || 0) < 0 && <span className="block text-[11px] font-semibold text-emerald-600">Advance in hand</span>}
                        </td>
                        <td className="table-td text-right">
                          <div className="flex flex-col items-end gap-2">
                            <button type="button" onClick={() => openWagePayment(worker)} className="flex items-center gap-1 rounded-lg bg-brand-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-brand-700"><CreditCard className="h-3.5 w-3.5" /> Pay Wage</button>
                            <button type="button" aria-expanded={attendanceCalendarWorkerId === worker.id} onClick={() => setAttendanceCalendarWorkerId((current) => current === worker.id ? '' : worker.id)} className="flex items-center gap-1 rounded-lg border border-brand-200 bg-brand-50 px-3 py-1.5 text-xs font-semibold text-brand-800 hover:bg-brand-100"><CalendarCheck className="h-3.5 w-3.5" /> {attendanceCalendarWorkerId === worker.id ? 'Hide Calendar' : 'Monthly Calendar'}</button>
                          </div>
                        </td>
                      </tr>
                      {attendanceCalendarWorkerId === worker.id && (
                        <tr className="bg-stone-50/70">
                          <td colSpan={7} className="px-5 py-4">
                            <div className="mx-auto max-w-sm rounded-xl border border-stone-200 bg-white p-3">
                              <div className="mb-3 flex items-center justify-between gap-1">
                                <span className="text-xs font-bold text-stone-800">{worker.name} · {calendarMonthDate.toLocaleDateString('en-IN', { month: 'long', year: 'numeric' })}</span>
                                <div className="flex items-center gap-1">
                                  <button type="button" aria-label={`Previous month for ${worker.name}`} onClick={() => setAttendanceCalendarMonth((month) => shiftMonthKey(month, -1))} className="rounded-md border border-stone-300 px-2 py-1 text-xs font-semibold text-stone-700 hover:bg-stone-50">←</button>
                                  <button type="button" aria-label={`Next month for ${worker.name}`} onClick={() => setAttendanceCalendarMonth((month) => shiftMonthKey(month, 1))} className="rounded-md border border-stone-300 px-2 py-1 text-xs font-semibold text-stone-700 hover:bg-stone-50">→</button>
                                </div>
                              </div>
                              <div className="mb-3 flex flex-wrap gap-x-3 gap-y-1 text-[10px] font-medium text-stone-600">
                                <span className="flex items-center gap-1"><span className="h-2.5 w-2.5 rounded bg-brand-500" /> Present</span>
                                <span className="flex items-center gap-1"><span className="h-2.5 w-2.5 rounded bg-rose-500" /> Absent</span>
                                <span className="flex items-center gap-1"><span className="h-2.5 w-2.5 rounded bg-amber-500" /> Half day</span>
                              </div>
                              <div className="grid grid-cols-7 gap-1">
                                {['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((day, index) => <div key={`${day}-${index}`} className="py-1 text-center text-[9px] font-bold text-stone-400">{day}</div>)}
                                {Array.from({ length: calendarStartOffset }, (_, index) => <div key={`empty-${index}`} aria-hidden="true" />)}
                                {Array.from({ length: calendarDayCount }, (_, index) => {
                                  const day = index + 1;
                                  const status = (worker.logs || []).find((log: any) => String(log.date).slice(0, 7) === attendanceCalendarMonth && Number(String(log.date).slice(8, 10)) === day)?.attendanceStatus;
                                  const color = status === 'PRESENT' ? 'border-brand-600 bg-brand-500 text-white' : status === 'ABSENT' ? 'border-rose-600 bg-rose-500 text-white' : status === 'HALF_DAY' ? 'border-amber-600 bg-amber-500 text-white' : 'border-stone-200 bg-white text-stone-600';
                                  const label = status === 'PRESENT' ? 'Present' : status === 'ABSENT' ? 'Absent' : status === 'HALF_DAY' ? 'Half day' : 'Not marked';
                                  return <div key={day} aria-label={`${worker.name}, ${attendanceCalendarMonth}-${String(day).padStart(2, '0')}: ${label}`} title={label} className={`flex aspect-square items-center justify-center rounded-md border text-xs font-bold ${color}`}>{day}</div>;
                                })}
                              </div>
                            </div>
                          </td>
                        </tr>
                      )}
                    </React.Fragment>
                  );
                })}
              </tbody>
              <tfoot className="border-t-2 border-stone-200 bg-stone-50">
                <tr className="text-sm font-extrabold text-stone-900">
                  <td className="table-td" />
                  <td className="table-td">Grand Total</td>
                  <td className="table-td text-right text-violet-700">₹{tableEarnedTotal.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</td>
                  <td className="table-td text-right text-sky-700">₹{tablePaidTotal.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</td>
                  <td className="table-td text-right text-amber-800">₹{tablePendingTotal.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</td>
                  <td className={`table-td text-right ${totalOutstandingDue < 0 ? 'text-emerald-700' : 'text-rose-700'}`}>{formatRupees(totalOutstandingDue)}</td>
                  <td className="table-td" />
                </tr>
              </tfoot>
            </table>
          </div>
        )}
      </Section>

      {/* Modal: Register Labourer */}
      <Modal
        isOpen={isWorkerModalOpen}
        onClose={() => setIsWorkerModalOpen(false)}
        title="Register Farm Worker / Labourer"
        subtitle="Add worker profile and wage agreement"
      >
        <form onSubmit={handleCreateWorker} className="space-y-4">
          <div>
            <label className="label-field">
              Worker Full Name *
            </label>
            <input
              type="text"
              required
              placeholder="e.g. Rameshwar Yadav"
              value={workerForm.name}
              onChange={(e) => setWorkerForm({ ...workerForm, name: e.target.value })}
              className="input-field"
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="label-field">
                Phone Number
              </label>
              <input
                type="text"
                placeholder="+91 98261 00000"
                value={workerForm.phone}
                onChange={(e) => setWorkerForm({ ...workerForm, phone: e.target.value })}
                className="input-field"
              />
            </div>
            <div>
              <label className="label-field">
                Worker Type
              </label>
              <select
                value={workerForm.workerType}
                onChange={(e) => setWorkerForm({ ...workerForm, workerType: e.target.value })}
                className="select-field"
              >
                <option value="DAILY_WAGE">Daily Wage</option>
                <option value="CONTRACT">Contract / Theka</option>
                <option value="PERMANENT">Permanent / Monthly</option>
              </select>
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="label-field">
                {workerForm.workerType === 'PERMANENT' ? 'Monthly Salary (₹ / Month) *' : 'Daily Wage Rate (₹ / Day) *'}
              </label>
              <input
                type="number"
                required
                min="0"
                step="0.01"
                value={workerForm.workerType === 'PERMANENT' ? workerForm.monthlySalary : workerForm.dailyWage}
                onChange={(e) => setWorkerForm(workerForm.workerType === 'PERMANENT' ? { ...workerForm, monthlySalary: e.target.value } : { ...workerForm, dailyWage: e.target.value })}
                placeholder={workerForm.workerType === 'PERMANENT' ? 'Monthly salary amount' : 'Daily wage amount'}
                className="input-field font-bold"
              />
            </div>
            <div>
              <label className="label-field">
                Emergency Contact
              </label>
              <input
                type="text"
                placeholder="Relative name and phone"
                value={workerForm.emergencyContact}
                onChange={(e) => setWorkerForm({ ...workerForm, emergencyContact: e.target.value })}
                className="input-field"
              />
            </div>
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={() => setIsWorkerModalOpen(false)}
              className="btn-secondary"
            >
              Cancel
            </button>
            <button
              type="submit"
              className="btn-primary"
            >
              Register Worker
            </button>
          </div>
        </form>
      </Modal>

      {/* Modal: Log Daily Work */}
      <Modal
        isOpen={isLogWorkModalOpen}
        onClose={() => setIsLogWorkModalOpen(false)}
        title="Log Daily Attendance"
        subtitle="Mark each active worker Present, Absent, or Half Day"
        maxWidth="2xl"
      >
        <form onSubmit={handleLogWork} className="space-y-4">
          <label className="label-field">Attendance Date
            <input type="date" required value={logWorkForm.date} onChange={(e) => { setAttendance({}); setLogWorkForm({ ...logWorkForm, date: e.target.value }); }} className="mt-1 input-field" />
          </label>
          <label className="label-field">Search Worker
            <span className="relative mt-1 block"><Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-stone-400" /><input type="search" value={attendanceSearch} onChange={(event) => setAttendanceSearch(event.target.value)} placeholder="Type a worker name" className="w-full rounded-xl border border-stone-300 bg-white py-2 pl-9 pr-3 text-sm focus:border-brand-500 focus:outline-none focus:ring-2 focus:ring-brand-500/30" /></span>
          </label>
          <div className="grid grid-cols-2 gap-2 rounded-xl border border-brand-100 bg-brand-50 p-3 sm:grid-cols-5">
            <div><p className="text-xs font-medium text-brand-700">Selected</p><p className="text-lg font-bold text-brand-950">{selectedAttendanceWorkers.length}</p></div>
            <div><p className="text-xs font-medium text-brand-700">Present</p><p className="text-lg font-bold text-brand-900">{selectedPresentCount}</p></div>
            <div><p className="text-xs font-medium text-amber-700">Half Day</p><p className="text-lg font-bold text-amber-900">{selectedHalfDayCount}</p></div>
            <div><p className="text-xs font-medium text-rose-700">Absent</p><p className="text-lg font-bold text-rose-900">{selectedAbsentCount}</p></div>
            <div className="col-span-2 border-t border-brand-100 pt-2 sm:col-span-1 sm:border-l sm:border-t-0 sm:pl-3 sm:pt-0"><p className="text-xs font-medium text-brand-700">Estimated Wage</p><p className="text-lg font-bold text-brand-950">₹{selectedAttendanceWage.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</p></div>
          </div>
          <div className="space-y-2">
            {loadingAttendance && <p className="rounded-xl bg-stone-50 p-4 text-center text-sm text-stone-500">Checking attendance for this date…</p>}
            {!loadingAttendance && visibleAttendanceWorkers.map((worker) => (
              <div key={worker.id} className={`rounded-xl border p-3 ${worker.workerType === 'PERMANENT' ? 'border-violet-300 bg-violet-50/60' : Number(worker.dailyWage) === 400 ? 'border-stone-200 bg-stone-50' : 'border-stone-200 bg-white'}`}>
                <div className="mb-2 flex items-center justify-between gap-2"><p className="font-semibold text-stone-800">{worker.name}</p><div className="flex gap-1"><button type="button" aria-label={`Move ${worker.name} up`} disabled={activeAttendanceWorkers[0]?.id === worker.id} onClick={() => moveAttendanceWorker(worker.id, -1)} className="rounded-md border border-stone-300 bg-white p-1.5 text-stone-600 hover:bg-stone-50 disabled:opacity-30"><ChevronUp className="h-4 w-4" /></button><button type="button" aria-label={`Move ${worker.name} down`} disabled={activeAttendanceWorkers[activeAttendanceWorkers.length - 1]?.id === worker.id} onClick={() => moveAttendanceWorker(worker.id, 1)} className="rounded-md border border-stone-300 bg-white p-1.5 text-stone-600 hover:bg-stone-50 disabled:opacity-30"><ChevronDown className="h-4 w-4" /></button></div></div>
                <p className="mb-2 text-xs text-stone-500">{worker.workerType === 'PERMANENT' ? `Monthly · ₹${Number(worker.monthlySalary || 0).toLocaleString()} ÷ ${daysInMonth(logWorkForm.date)} days = ₹${(Number(worker.monthlySalary || 0) / daysInMonth(logWorkForm.date)).toLocaleString('en-IN', { maximumFractionDigits: 2 })}/day` : `₹${worker.dailyWage}/day`}</p>
                <div className="grid grid-cols-3 gap-2">
                  {(['PRESENT', 'ABSENT', 'HALF_DAY'] as const).map((status) => {
                    const label = status === 'HALF_DAY' ? 'Half Day' : status === 'PRESENT' ? 'Present' : 'Absent';
                    const active = attendance[worker.id] === status;
                    return <button key={status} type="button" aria-pressed={active} onClick={() => setAttendance((current) => {
                      const next = { ...current };
                      if (next[worker.id] === status) delete next[worker.id];
                      else next[worker.id] = status;
                      return next;
                    })} className={`rounded-lg border px-2 py-2 text-sm font-semibold ${active ? (status === 'ABSENT' ? 'border-rose-600 bg-rose-600 text-white' : 'border-brand-600 bg-brand-600 text-white') : 'border-stone-300 bg-white text-stone-700 hover:bg-stone-50'}`}>{label}</button>;
                  })}
                </div>
              </div>
            ))}
            {!loadingAttendance && activeAttendanceWorkers.length === 0 && <p className="rounded-xl bg-stone-50 p-4 text-center text-sm text-stone-500">All active workers already have attendance recorded for this date.</p>}
            {!loadingAttendance && activeAttendanceWorkers.length > 0 && visibleAttendanceWorkers.length === 0 && <p className="rounded-xl bg-stone-50 p-4 text-center text-sm text-stone-500">No workers match that name.</p>}
          </div>
          <div className="flex justify-end gap-2 pt-2">
            <button type="button" onClick={() => setIsLogWorkModalOpen(false)} className="btn-secondary">Cancel</button>
            <button type="submit" disabled={loadingAttendance || activeAttendanceWorkers.length === 0 || !activeAttendanceWorkers.some((worker) => attendance[worker.id])} className="btn-primary">Save Attendance</button>
          </div>
        </form>
      </Modal>

      {/* Modal: Make Wage Payment */}
      <Modal
        isOpen={isPaymentModalOpen}
        onClose={() => { setIsPaymentModalOpen(false); setEditingPaymentId(''); }}
        title={editingPaymentId ? `Edit Wage Payment · ${selectedWorkerForPay?.name}` : `Pay Wages to ${selectedWorkerForPay?.name}`}
        subtitle={`Month due (${new Date(`${summaryMonth}-01T12:00:00`).toLocaleDateString('en-IN', { month: 'short', year: 'numeric' })}): ₹${getWorkerMonthSummary(selectedWorkerForPay || {}).pending.toLocaleString('en-IN', { maximumFractionDigits: 2 })} · ${Number(selectedWorkerForPay?.balancePending || 0) < 0 ? 'Advance in hand' : 'Total due since start'}: ${formatRupees(Number(selectedWorkerForPay?.balancePending || 0))}`}
      >
        <form onSubmit={handleRecordPayment} className="space-y-4">
          {editingPaymentId && (
            <div className="rounded-xl border border-brand-200 bg-brand-50 p-3 text-sm font-semibold text-brand-800">
              Editing an existing payment. Save changes or cancel to add a new payment instead.
            </div>
          )}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="label-field">
                Payment Amount (₹) *
              </label>
              <input
                type="number"
                required
                value={paymentForm.amount}
                onChange={(e) => setPaymentForm({ ...paymentForm, amount: e.target.value })}
                className="input-field font-extrabold text-base text-brand-800"
              />
            </div>
            <div>
              <label className="label-field">
                Payment Date *
              </label>
              <input
                type="date"
                required
                value={paymentForm.date}
                onChange={(e) => setPaymentForm({ ...paymentForm, date: e.target.value })}
                className="input-field"
              />
            </div>
          </div>

          <div className="rounded-xl border border-amber-200 bg-amber-50 p-3 text-sm">
            <div className="flex justify-between gap-3"><span className="text-amber-900">Due this month before payment</span><strong className="text-amber-950">₹{getWorkerMonthSummary(selectedWorkerForPay || {}).pending.toLocaleString('en-IN', { maximumFractionDigits: 2 })}</strong></div>
            <div className="mt-1 flex justify-between gap-3"><span className="text-amber-900">Estimated month balance after payment</span><strong className="text-amber-950">₹{Math.max(0, getWorkerMonthSummary(selectedWorkerForPay || {}).pending - (Number(paymentForm.amount) || 0)).toLocaleString('en-IN', { maximumFractionDigits: 2 })}</strong></div>
            <div className="mt-1 flex justify-between gap-3 border-t border-amber-200 pt-1"><span className={`font-semibold ${Number(selectedWorkerForPay?.balancePending || 0) < 0 ? 'text-emerald-900' : 'text-rose-900'}`}>{Number(selectedWorkerForPay?.balancePending || 0) < 0 ? 'Advance in hand (since start)' : 'Total outstanding due (since start)'}</span><strong className={Number(selectedWorkerForPay?.balancePending || 0) < 0 ? 'text-emerald-950' : 'text-rose-950'}>{formatRupees(Number(selectedWorkerForPay?.balancePending || 0))}</strong></div>
          </div>

          <div>
            <label className="label-field">
              Payment Method
            </label>
            <select
              value={paymentForm.paymentMode}
              onChange={(e) => setPaymentForm({ ...paymentForm, paymentMode: e.target.value })}
              className="select-field"
            >
              <option value="CASH">Cash</option>
              <option value="UPI">UPI / PhonePe / Google Pay</option>
              <option value="BANK_TRANSFER">Bank Transfer</option>
            </select>
          </div>

          <div>
            <label className="label-field">
              Remarks
            </label>
            <input
              type="text"
              placeholder="e.g. Cleared week 3 dues via cash"
              value={paymentForm.notes}
              onChange={(e) => setPaymentForm({ ...paymentForm, notes: e.target.value })}
              className="input-field"
            />
          </div>

          <div className="flex justify-end gap-2 pt-2">
            {editingPaymentId ? (
              <button
                type="button"
                onClick={() => {
                  setEditingPaymentId('');
                  setPaymentForm({ labourerId: selectedWorkerForPay?.id || '', date: indiaDateKey(), amount: '', paymentMode: 'CASH', notes: '' });
                }}
                className="btn-secondary"
              >
                Cancel Edit
              </button>
            ) : (
              <button
                type="button"
                onClick={() => setIsPaymentModalOpen(false)}
                className="btn-secondary"
              >
                Cancel
              </button>
            )}
            <button
              type="submit"
              className="btn-primary"
            >
              {editingPaymentId ? 'Update Payment' : 'Confirm Payment'}
            </button>
          </div>
        </form>

        <div className="mt-5 border-t border-stone-200 pt-4">
          <div className="mb-2 flex items-center justify-between">
            <h4 className="text-sm font-bold text-stone-800">Payment History</h4>
            <span className="text-xs font-semibold text-sky-700">Total paid: ₹{Number(selectedWorkerForPay?.totalPaid || 0).toLocaleString('en-IN', { maximumFractionDigits: 2 })}</span>
          </div>
          {(() => {
            const paymentHistory = [...(selectedWorkerForPay?.payments || [])].sort((a: any, b: any) => new Date(b.date).getTime() - new Date(a.date).getTime());
            if (!paymentHistory.length) return <p className="rounded-xl bg-stone-50 p-4 text-center text-sm text-stone-500">No wage payments recorded yet.</p>;
            return (
              <div className="max-h-64 space-y-2 overflow-y-auto pr-1">
                {paymentHistory.map((payment: any) => (
                  <div key={payment.id} className={`flex items-center justify-between gap-3 rounded-xl border p-3 ${editingPaymentId === payment.id ? 'border-brand-400 bg-brand-50' : 'border-stone-200 bg-white'}`}>
                    <div className="min-w-0">
                      <p className="font-bold text-stone-900">₹{Number(payment.amount).toLocaleString('en-IN', { maximumFractionDigits: 2 })}</p>
                      <p className="text-xs text-stone-500">{new Date(payment.date).toLocaleDateString('en-IN', { day: '2-digit', month: 'short', year: 'numeric' })} · {String(payment.paymentMode || 'CASH').replace('_', ' ')}</p>
                      {payment.notes && <p className="truncate text-xs text-stone-400">{payment.notes}</p>}
                    </div>
                    <div className="flex flex-shrink-0 items-center gap-1">
                      <button type="button" onClick={() => openPaymentForEdit(selectedWorkerForPay, payment)} title="Edit payment" aria-label="Edit payment" className="rounded-lg border border-stone-300 bg-white p-1.5 text-stone-500 hover:border-brand-300 hover:text-brand-700"><Pencil className="h-4 w-4" /></button>
                      <button type="button" onClick={() => handleDeletePayment(payment)} title="Delete payment" aria-label="Delete payment" className="rounded-lg border border-stone-300 bg-white p-1.5 text-stone-500 hover:border-rose-300 hover:text-rose-600"><Trash2 className="h-4 w-4" /></button>
                    </div>
                  </div>
                ))}
              </div>
            );
          })()}
        </div>
      </Modal>
    </PageShell>
  );
}