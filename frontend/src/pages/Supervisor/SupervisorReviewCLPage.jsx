// src/pages/Supervisor/SupervisorReviewCLPage.jsx
import { useEffect, useState } from 'react';
import { useParams, useNavigate, useSearchParams } from 'react-router-dom';
import { apiRequest } from '../../api/client';
import { jsPDF } from 'jspdf';
import 'jspdf-autotable';
import Modal from '../../components/Modal';
import { displayStatus } from '../../utils/statusHelper';
import { competencyLabel } from '../../utils/competencyLabel';
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL;
function SupervisorReviewCLPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const viewOnly = searchParams.get('viewOnly') === 'true';
  const [user, setUser] = useState(null);
  const [cl, setCl] = useState(null);
  const [auditTrail, setAuditTrail] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [actionLoading, setActionLoading] = useState(false);

  // separate remarks state:
  const [resubmitRemarks, setResubmitRemarks] = useState(''); // when CL is DRAFT
  const [returnRemarks, _setReturnRemarks] = useState('');     // when CL is PENDING_MANAGER
  const [modal, setModal] = useState({ isOpen: false, title: '', message: '', type: 'info', isConfirm: false, onConfirm: null });

  const showModal = (title, message, type = 'info') => {
    setModal({ isOpen: true, title, message, type, isConfirm: false, onConfirm: null });
  };

  const showConfirmModal = (title, message, onConfirm, type = 'warning') => {
    setModal({ isOpen: true, title, message, type, isConfirm: true, onConfirm });
  };

  const closeModal = () => {
    setModal({ isOpen: false, title: '', message: '', type: 'info', isConfirm: false, onConfirm: null });
  };

  // ==========================
  // AUTH GUARD
  // ==========================
  useEffect(() => {
    const stored = localStorage.getItem('user');
    if (!stored) {
      window.location.href = '/login';
      return;
    }

    const parsed = JSON.parse(stored);
    const myRoles = Array.isArray(parsed.roles) && parsed.roles.length ? parsed.roles : [parsed.role];
    if (!myRoles.some((r) => ['Supervisor', 'Admin'].includes(r))) {
      showModal('Access Denied', 'Only Supervisors can view this page.', 'error');
      setTimeout(() => window.location.href = '/', 2000);
      return;
    }

    setUser(parsed);
  }, []);

  // ==========================
  // LOAD CL DETAILS
  // ==========================
  useEffect(() => {
    if (!user) return;

    async function loadCL() {
      try {
        const [clData, trail] = await Promise.all([
          apiRequest(`/api/cl/${id}`, { method: 'GET' }),
          apiRequest(`/api/cl/${id}/audit-trail`, { method: 'GET' })
        ]);
        
        setCl(clData);
        console.log('SupervisorReviewCL - Loaded CL data:', clData);
        console.log('Manager name:', clData.manager_name);
        console.log('AM name:', clData.am_name);
        setAuditTrail(trail || []);

        // if there are existing supervisor remarks, you can optionally prefill
        if (clData.supervisor_remarks) {
          setResubmitRemarks(clData.supervisor_remarks);
        }
      } catch (err) {
        console.error(err);
        setError('Failed to load CL details.');
      } finally {
        setLoading(false);
      }
    }

    loadCL();
  }, [user, id]);

  // ==========================
  // APPROVE HANDLER
  // (This is the “manager approve” style action; if you
  //  keep it, it just moves CL forward without remarks)
  // ==========================
  function _confirmApprove() {
    showConfirmModal('Confirm Approval', 'Are you sure you want to approve this CL?', _executeApprove, 'info');
  }

  async function _executeApprove() {
    closeModal();
    setActionLoading(true);
    try {
      await apiRequest(`/api/cl/${id}/manager/approve`, {
        method: 'POST',
        body: JSON.stringify({})
      });
      showModal('Success', 'CL approved successfully!', 'success');
      setTimeout(() => navigate('/supervisor'), 2000);
    } catch (err) {
      console.error(err);
      showModal('Error', err.message || 'Failed to approve CL', 'error');
    } finally {
      setActionLoading(false);
    }
  }

  // ==========================
  // RETURN HANDLER (to employee)
  // ==========================
  function _confirmReturn() {
    if (!returnRemarks.trim()) {
      showModal('Validation Error', 'Please provide remarks before returning the CL', 'warning');
      return;
    }
    showConfirmModal('Confirm Return', 'Are you sure you want to return this CL to the employee?', _executeReturn, 'warning');
  }

  async function _executeReturn() {
    closeModal();
    setActionLoading(true);
    try {
      await apiRequest(`/api/cl/${id}/manager/return`, {
        method: 'POST',
        body: JSON.stringify({ remarks: returnRemarks })
      });
      showModal('Success', 'CL returned successfully!', 'success');
      setTimeout(() => navigate('/supervisor'), 2000);
    } catch (err) {
      console.error(err);
      showModal('Error', err.message || 'Failed to return CL', 'error');
    } finally {
      setActionLoading(false);
    }
  }

  // ==========================
  // RESUBMIT HANDLER (after being returned)
  // status === 'DRAFT'
  // ==========================
  function confirmResubmit() {
    showConfirmModal('Confirm Resubmission', 'Are you sure you want to resubmit this CL?', executeResubmit, 'info');
  }

  async function executeResubmit() {
    closeModal();
    setActionLoading(true);
    try {
      // 1) Save items
      await apiRequest(`/api/cl/${id}`, {
        method: 'PUT',
        body: JSON.stringify({ items: cl.items })
      });

      // 2) Resubmit with supervisor remarks
      await apiRequest(`/api/cl/${id}/submit`, {
        method: 'POST',
        body: JSON.stringify({ remarks: resubmitRemarks })
      });

      showModal('Success', 'CL resubmitted successfully!', 'success');
      setTimeout(() => navigate('/supervisor'), 2000);
    } catch (err) {
      console.error(err);
      showModal('Error', err.message || 'Failed to resubmit CL', 'error');
    } finally {
      setActionLoading(false);
    }
  }

  // ==========================
  // RENDER STATES
  // ==========================
  if (!user) return null;
  if (loading) return <div className="p-8">Loading CL...</div>;
  if (error) return <div className="p-8 text-red-600">{error}</div>;
  if (!cl) return <div className="p-8">CL not found</div>;

  // ==========================
  // COMPUTE TOTAL SCORE & PROFICIENCY LEVEL
  // ==========================
  const items = cl?.items || [];
  const totalScore = items.reduce((sum, it) => sum + (Number(it.score) || 0), 0);

  const getProficiencyLevel = (score) => {
    if (score >= 4.5) return { level: 5, name: 'Expert', color: 'bg-purple-100 border-purple-400' };
    if (score >= 3.5) return { level: 4, name: 'Advanced', color: 'bg-green-100 border-green-400' };
    if (score >= 2.5) return { level: 3, name: 'Intermediate', color: 'bg-blue-100 border-blue-400' };
    if (score >= 1.5) return { level: 2, name: 'Novice', color: 'bg-yellow-100 border-yellow-400' };
    return { level: 1, name: 'Fundamental Awareness', color: 'bg-orange-100 border-orange-400' };
  };

  const proficiency = getProficiencyLevel(totalScore);

  // Normalize / destructure for readability
  const {
    status,
    employee_name,
    employee_id,
    employee_email,
    department_name,
    position_title,
    supervisor_name,
    manager_name,
    am_name,
    _supervisor_remarks,
    _manager_remarks,
    _employee_remarks,
    _hr_remarks,
    _updated_at,
  } = cl;

  // Compute display status: check if there's a recent RETURNED action in audit trail
  let displayStatusText = displayStatus(status);
  if (status === 'DRAFT' && auditTrail.length > 0) {
    const lastReturnedAction = auditTrail.filter(e => e.action_type.includes('RETURNED')).pop();
    if (lastReturnedAction) {
      displayStatusText = `Returned by ${lastReturnedAction.actor_name} (${lastReturnedAction.actor_role})`;
    }
  }

  // Export CL to CSV (competencies + header info)
  function handleExportCSV() {
    try {
      const headers = [
        ['Employee Name', employee_name || ''],
        ['Employee ID', employee_id || ''],
        ['Email', employee_email || ''],
        ['Department', department_name || ''],
        ['Position', position_title || ''],
        ['Status', status || ''],
        ['Total Final Score', totalScore.toFixed(2)],
        ['Proficiency Level', `Level ${proficiency.level} - ${proficiency.name}`],
      ];

      const tableHeader = [
        'Competency',
        'MPLR',
        'Assigned Level',
        'Weight (%)',
        'Score',
        'Comments',
        'PDF Path'
      ];

      const tableRows = (items || []).map(it => [
        it.competency_name ?? '',
        it.required_level ?? '',
        it.assigned_level ?? '',
        Number(it.weight || 0).toFixed(2),
        Number(it.score || 0).toFixed(2),
        (it.justification || '').replace(/\n/g, ' '),
        it.pdf_path ? `${import.meta.env.VITE_API_BASE_URL}/${it.pdf_path}` : ''
      ]);

      // Build CSV content
      const escape = (v) => {
        const s = String(v ?? '');
        if (s.includes(',') || s.includes('\n') || s.includes('"')) {
          return '"' + s.replace(/"/g, '""') + '"';
        }
        return s;
      };

      const lines = [];
      headers.forEach(row => lines.push(row.map(escape).join(',')));
      lines.push('');
      lines.push(tableHeader.map(escape).join(','));
      tableRows.forEach(row => lines.push(row.map(escape).join(',')));

      const csv = '\ufeff' + lines.join('\n'); // BOM for Excel compatibility
      const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      const safeName = (employee_name || 'employee').replace(/[^a-z0-9_-]/gi, '_');
      a.href = url;
      a.download = `CL_${id}_${safeName}.csv`;
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      URL.revokeObjectURL(url);
    } catch (e) {
      console.error('CSV export failed', e);
      alert('Failed to export CSV.');
    }
  }

  // Export structured PDF using jsPDF + autoTable
  function handleExportPDF() {
    try {
      const doc = new jsPDF({ unit: 'pt', format: 'a4' });

      const safeName = (employee_name || 'employee').replace(/[^a-z0-9_-]/gi, '_');

      // Title
      doc.setFontSize(14);
      doc.text(`Competency Leveling (CL) Review`, 40, 40);
      doc.setFontSize(10);
      doc.text(`Status: ${displayStatus(status)}`, 40, 58);

      // Employee info block
      const infoY = 80;
      const infoLines = [
        `Employee Name: ${employee_name || ''}`,
        `Employee ID: ${employee_id || ''}`,
        `Email: ${employee_email || ''}`,
        `Position: ${position_title || ''}`,
        `Department: ${department_name || ''}`,
        `Total Final Score: ${totalScore.toFixed(2)}`,
        `Proficiency Level: Level ${proficiency.level} - ${proficiency.name}`,
      ];
      let y = infoY;
      doc.setFontSize(9);
      infoLines.forEach(line => { doc.text(line, 40, y); y += 14; });

      // Competency table
      const head = [[
        'Competency', 'MPLR', 'Assigned Level', 'Weight (%)', 'Score', 'Comments'
      ]];
      const body = (items || []).map(it => [
        it.competency_name ?? '',
        it.required_level ?? '',
        it.assigned_level ?? '',
        Number(it.weight || 0).toFixed(2),
        Number(it.score || 0).toFixed(2),
        (it.justification || '').replace(/\n/g, ' ')
      ]);

      doc.autoTable({
        startY: y + 10,
        head,
        body,
        styles: { fontSize: 8, cellPadding: 3 },
        headStyles: { fillColor: [240, 240, 240], textColor: 20 },
        theme: 'grid',
      });

      // Footer
      const pageCount = doc.internal.getNumberOfPages();
      for (let i = 1; i <= pageCount; i++) {
        doc.setPage(i);
        doc.setFontSize(8);
        const footerText = `CL Review • Generated ${new Date().toLocaleString()} • Page ${i} of ${pageCount}`;
        doc.text(footerText, 40, doc.internal.pageSize.getHeight() - 20);
      }

      doc.save(`CL_${id}_${safeName}.pdf`);
    } catch (e) {
      console.error('PDF export failed', e);
      alert('Failed to export PDF.');
    }
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 to-slate-100 p-4">
      <div className="max-w-6xl mx-auto">
        <div className="bg-gradient-to-br from-white to-slate-50 rounded-2xl shadow-2xl overflow-hidden border border-slate-200">
          {/* Header */}
          <div className="flex items-center justify-between px-6 py-4 border-b border-slate-200 bg-slate-50/80">
            <div>
              <h1 className="text-lg font-semibold text-slate-800">Review CL</h1>
              <p className="text-xs text-slate-500 mt-0.5">Status: <strong>{displayStatusText}</strong></p>
            </div>
            <div className="flex items-center gap-2">
              <button
                onClick={handleExportCSV}
                className="px-3 py-2 text-sm rounded-md border border-slate-300 text-slate-700 hover:bg-slate-100"
                title="Download CSV"
              >
                Export CSV
              </button>
              <button
                onClick={handleExportPDF}
                className="px-3 py-2 text-sm rounded-md border border-slate-300 text-slate-700 hover:bg-slate-100"
                title="Print to PDF"
              >
                Export PDF
              </button>
              <button
                onClick={() => navigate('/supervisor')}
                className="text-slate-500 hover:text-slate-700 px-4 py-2 rounded-md hover:bg-slate-100 text-sm transition"
              >
                ← Back to Dashboard
              </button>
            </div>
          </div>

          {/* Body */}
          <div className="px-6 py-4 overflow-y-auto space-y-4">

            {/* EMPLOYEE INFO */}
            <div className="bg-slate-50 border border-slate-200 rounded-lg p-3">
              <h3 className="text-sm font-semibold mb-2 text-slate-700">Employee Information</h3>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-3 text-sm">
                <div>
                  <span className="text-slate-600">Employee Name:</span>
                  <span className="ml-2 font-medium text-slate-800">{employee_name}</span>
                </div>
                <div>
                  <span className="text-slate-600">Supervisor:</span>
                  <span className="ml-2 font-medium text-slate-800">{supervisor_name || 'N/A'}</span>
                </div>
                <div>
                  <span className="text-slate-600">Employee ID:</span>
                  <span className="ml-2 font-medium text-slate-800">{employee_id}</span>
                </div>
                <div>
                  <span className="text-slate-600">Manager:</span>
                  <span className="ml-2 font-medium text-slate-800">{manager_name || 'N/A'}</span>
                </div>
                <div>
                  <span className="text-slate-600">Email:</span>
                  <span className="ml-2 font-medium text-slate-800">{employee_email}</span>
                </div>
                <div>
                  <span className="text-slate-600">Assistant Manager:</span>
                  <span className="ml-2 font-medium text-slate-800">{am_name || 'N/A'}</span>
                </div>
                <div>
                  <span className="text-slate-600">Position:</span>
                  <span className="ml-2 font-medium text-slate-800">{position_title}</span>
                </div>
                <div>
                  <span className="text-slate-600">Department:</span>
                  <span className="ml-2 font-medium text-slate-800">{department_name}</span>
                </div>
              </div>
            </div>

            {/* AUDIT TRAIL / PROCESS HISTORY */}
            {auditTrail.length > 0 && (
              <div className="bg-slate-50 border border-slate-200 rounded-lg p-3">
                <h3 className="text-sm font-semibold mb-2 text-slate-700">Process History</h3>
                <div className="space-y-2">
                  {auditTrail.map((event, idx) => {
                    // Format action label based on action type
                    let actionLabel = event.action_type;
                    if (event.action_type === 'CREATED') {
                      actionLabel = 'CREATED';
                    } else if (event.action_type.includes('AM_RETURNED')) {
                      actionLabel = 'RETURNED BY ASSISTANT MANAGER';
                    } else if (event.action_type.includes('AM_APPROVED')) {
                      actionLabel = 'APPROVED BY ASSISTANT MANAGER';
                    } else if (event.action_type.includes('MANAGER_RETURNED')) {
                      actionLabel = 'RETURNED BY MANAGER';
                    } else if (event.action_type.includes('MANAGER_APPROVED')) {
                      actionLabel = 'APPROVED BY MANAGER';
                    } else {
                      actionLabel = event.action_type.replace(/_/g, ' ');
                    }
                    
                    const actionColor = 
                      event.action_type.includes('APPROVED') ? 'text-green-600' :
                      event.action_type.includes('RETURNED') ? 'text-red-600' :
                      'text-blue-600';
                    
                    return (
                      <div key={idx} className="flex gap-3 pb-2 border-b border-slate-100 last:border-0">
                        <div className="flex-shrink-0 w-28 text-[10px] text-slate-500">
                          {new Date(event.timestamp).toLocaleString()}
                        </div>
                        <div className="flex-1">
                          <p className={`font-semibold text-xs ${actionColor}`}>
                            {actionLabel}
                          </p>
                          <p className="text-xs text-slate-700">
                            by <span className="font-medium">{event.actor_name}</span> ({event.actor_role})
                          </p>
                          {event.remarks && (
                            <p className="text-xs text-slate-600 mt-1 whitespace-pre-wrap">
                              Remarks: {event.remarks}
                            </p>
                          )}
                        </div>
                      </div>
                    );
                  })}
                </div>
              </div>
            )}

            {/* TOTAL SCORE CARD */}
            <div className="bg-gradient-to-r from-slate-600 to-slate-700 border border-slate-800 rounded-lg p-3 mb-3 shadow">
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-[10px] font-medium text-slate-100 mb-0.5">TOTAL FINAL SCORE</p>
                  <p className="text-2xl font-bold text-white">{totalScore.toFixed(2)}</p>
                </div>
                <div className="text-right">
                  <p className="text-[10px] font-medium text-slate-100 mb-0.5">PROFICIENCY LEVEL</p>
                  <p className="text-xl font-bold text-white">Level {proficiency.level}</p>
                  <p className="text-xs font-semibold text-slate-100">{proficiency.name}</p>
                </div>
              </div>
            </div>

            {/* COMPETENCIES TABLE */}
            <div className="bg-white border border-slate-200 rounded-lg p-3">
              <h3 className="text-sm font-semibold mb-2 text-slate-700">Competency Assessment</h3>
              <div className="overflow-x-auto">
                <table className="w-full text-xs border border-slate-200 rounded-md overflow-hidden">
                  <thead className="bg-slate-100 uppercase text-[11px] text-slate-700">
                    <tr>
                      <th className="px-2 py-1 text-left">Competency</th>
                      <th className="px-2 py-1 text-left">MPLR</th>
                      <th className="px-2 py-1 text-left">Level</th>
                      <th className="px-2 py-1 text-left">Weight (%)</th>
                      <th className="px-2 py-1 text-left">Score</th>
                      <th className="px-2 py-1 text-left">Comments (Justification / Trainings / Certificates, Etc)</th>
                      <th className="px-2 py-1 text-left">PDF</th>
                    </tr>
                  </thead>
                  <tbody className="bg-white">
                {items.map((item, idx) => (
                  <tr key={item.id} className="border-t border-slate-100">
                    <td className="px-2 py-1 text-slate-800">{competencyLabel(item.competency_name, item.competency_area)}</td>
                    <td className="px-2 py-1 text-slate-700">{item.required_level}</td>
                    <td className="px-2 py-1">
                      {status === 'DRAFT' ? (
                        <input
                          type="number"
                          min={1}
                          max={5}
                          value={item.assigned_level}
                          onChange={e => {
                            const updated = [...items];
                            updated[idx].assigned_level = Number(e.target.value);
                            updated[idx].score =
                              (Number(updated[idx].weight) / 100) *
                              Number(updated[idx].assigned_level);
                            setCl({ ...cl, items: updated });
                          }}
                          className="w-14 px-1 py-0.5 border border-slate-200 rounded text-xs text-slate-800"
                        />
                      ) : item.assigned_level}
                    </td>
                    <td className="px-2 py-1">
                      {status === 'DRAFT' ? (
                        <input
                          type="number"
                          min={0}
                          max={100}
                          step={0.01}
                          value={item.weight}
                          onChange={e => {
                            const updated = [...items];
                            updated[idx].weight = Number(e.target.value);
                            updated[idx].score =
                              (Number(updated[idx].weight) / 100) *
                              Number(updated[idx].assigned_level);
                            setCl({ ...cl, items: updated });
                          }}
                          className="w-16 px-1 py-0.5 border border-slate-200 rounded text-xs text-slate-800"
                        />
                      ) : `${Number(item.weight || 0).toFixed(2)}%`}
                    </td>
                    <td className="px-2 py-1 font-semibold text-slate-700">
                      {Number(item.score || 0).toFixed(2)}
                    </td>
                    <td className="px-2 py-1">
                      {status === 'DRAFT' ? (
                        <textarea
                          value={item.justification || ''}
                          onChange={e => {
                            const updated = [...items];
                            updated[idx].justification = e.target.value;
                            setCl({ ...cl, items: updated });
                          }}
                          className="w-full px-1 py-0.5 border border-slate-200 rounded text-xs text-slate-800 resize-y min-h-[40px]"
                          placeholder="Describe the development activity..."
                        />
                      ) : (item.justification || '—')}
                    </td>
                    <td className="px-2 py-1">
                      {status === 'DRAFT' ? (
                        <div className="flex items-center gap-1">
                          <input
                            type="file"
                            accept="application/pdf"
                            onChange={async (e) => {
                              const file = e.target.files[0];
                              if (!file) return;

                              try {
                                const formData = new FormData();
                                formData.append('file', file);

                                const response = await fetch(`${API_BASE_URL}/api/cl/upload`, {
                                  method: 'POST',
                                  headers: {
                                    'Authorization': `Bearer ${localStorage.getItem('token')}`
                                  },
                                  body: formData
                                });

                                if (!response.ok) {
                                  throw new Error('Upload failed');
                                }

                                const data = await response.json();
                                const updated = [...items];
                                updated[idx].pdf_path = data.filePath;
                                setCl({ ...cl, items: updated });
                                alert('PDF uploaded successfully!');
                              } catch (error) {
                                console.error('Upload error:', error);
                                alert('Failed to upload PDF: ' + error.message);
                              }
                            }}
                            className="hidden"
                            id={`pdf-${item.id}`}
                          />
                          <label
                            htmlFor={`pdf-${item.id}`}
                            className="cursor-pointer px-2 py-1 text-xs bg-blue-500 hover:bg-blue-600 text-white rounded"
                          >
                            {item.pdf_path ? 'Replace' : 'Add PDF'}
                          </label>
                          {item.pdf_path && (
                            <a
                              href={`${import.meta.env.VITE_API_BASE_URL}/${item.pdf_path}`}
                              target="_blank"
                              rel="noreferrer"
                              className="text-blue-600 hover:text-blue-800 underline text-xs"
                            >
                              View
                            </a>
                          )}
                        </div>
                      ) : (
                        item.pdf_path ? (
                          <a
                            href={`${import.meta.env.VITE_API_BASE_URL}/${item.pdf_path}`}
                            target="_blank"
                            rel="noreferrer"
                            className="text-blue-600 hover:text-blue-800 underline"
                          >
                            View
                          </a>
                        ) : (
                          <span className="text-slate-400 text-xs">No file</span>
                        )
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
                </table>
              </div>
            </div>

            {/* PROFICIENCY LEVEL GUIDE TABLE */}
            <div className="bg-white border border-slate-200 rounded-lg p-3 mb-3">
              <h3 className="text-sm font-semibold mb-2 text-slate-700">Proficiency Level Guide</h3>
              <div className="overflow-x-auto">
                <table className="w-full text-xs border border-slate-200 rounded-md overflow-hidden">
                  <thead className="bg-slate-100 uppercase text-[11px] text-slate-700">
                    <tr>
                      <th className="px-2 py-1 text-left">Level</th>
                      <th className="px-2 py-1 text-left">Proficiency</th>
                      <th className="px-2 py-1 text-left">Description</th>
                    </tr>
                  </thead>
                  <tbody className="bg-white">
                    <tr className="border-t border-slate-100">
                      <td className="px-2 py-1 font-semibold text-purple-600">5</td>
                      <td className="px-2 py-1 font-semibold text-purple-600">Expert</td>
                      <td className="px-2 py-1 text-slate-700">Advanced mastery; recognized authority; can innovate and lead others</td>
                    </tr>
                    <tr className="border-t border-slate-100">
                      <td className="px-2 py-1 font-semibold text-green-600">4</td>
                      <td className="px-2 py-1 font-semibold text-green-600">Advanced</td>
                      <td className="px-2 py-1 text-slate-700">Can apply independently in complex scenarios; mentors others</td>
                    </tr>
                    <tr className="border-t border-slate-100">
                      <td className="px-2 py-1 font-semibold text-slate-600">3</td>
                      <td className="px-2 py-1 font-semibold text-slate-600">Intermediate</td>
                      <td className="px-2 py-1 text-slate-700">Solid working knowledge; can perform tasks with minimal guidance</td>
                    </tr>
                    <tr className="border-t border-slate-100">
                      <td className="px-2 py-1 font-semibold text-yellow-600">2</td>
                      <td className="px-2 py-1 font-semibold text-yellow-600">Novice</td>
                      <td className="px-2 py-1 text-slate-700">Basic understanding; requires supervision and support</td>
                    </tr>
                    <tr className="border-t border-slate-100">
                      <td className="px-2 py-1 font-semibold text-orange-600">1</td>
                      <td className="px-2 py-1 font-semibold text-orange-600">Fundamental Awareness</td>
                      <td className="px-2 py-1 text-slate-700">Limited exposure; general familiarity with concepts</td>
                    </tr>
                  </tbody>
                </table>
              </div>
            </div>

            {/* ACTIONS - DRAFT (resubmit) */}
            {status === 'DRAFT' && !viewOnly && (
              <div className="bg-white border border-slate-200 rounded-lg p-3">
                <h3 className="text-sm font-semibold mb-2 text-slate-700">Resubmission</h3>
                <p className="text-xs text-slate-600 mb-3">
                  This CL has been returned for revision. You may modify the competencies
                  and add optional remarks for the next reviewer, then resubmit when ready.
                </p>

                <div className="mb-3">
                  <label className="block text-xs font-medium text-slate-700 mb-1">
                    Supervisor Remarks for Resubmission (optional)
                  </label>
                  <textarea
                    value={resubmitRemarks}
                    onChange={(e) => setResubmitRemarks(e.target.value)}
                    placeholder="Add any notes or clarification for the next reviewer..."
                    className="w-full border border-slate-200 rounded-md px-2 py-1 text-xs text-slate-800 focus:outline-none focus:ring-1 focus:ring-blue-500"
                    rows="3"
                  />
                </div>

                <button
                  onClick={confirmResubmit}
                  disabled={actionLoading}
                  className="px-5 py-2 text-sm bg-blue-600 hover:bg-blue-700 text-white rounded-md disabled:opacity-50 shadow-sm"
                >
                  {actionLoading ? 'Processing...' : 'Resubmit CL'}
                </button>
              </div>
            )}


            {/* ACTIONS - PENDING_MANAGER (approve/return) */}
            {status === 'PENDING_MANAGER' && !viewOnly && (
              <div className="bg-slate-50 border border-slate-200 rounded-lg p-3 text-center">
                <p className="text-sm text-slate-600">
                  This CL is pending manager approval. View only mode.
                </p>
              </div>
            )}

            {/* VIEW ONLY - For other statuses or viewOnly mode */}
            {(viewOnly || !['DRAFT', 'PENDING_MANAGER'].includes(status)) && (
              <div className="bg-slate-50 border border-slate-200 rounded-lg p-3 text-center">
                <p className="text-sm text-slate-600">
                  {viewOnly ? (
                    <span>View only - This is a historical record from recent actions.</span>
                  ) : (
                    <span>This CL is in <strong>{status}</strong> status. View only - no actions available.</span>
                  )}
                </p>
              </div>
            )}
          </div>
        </div>
      </div>

      <Modal
        isOpen={modal.isOpen}
        onClose={closeModal}
        onConfirm={modal.onConfirm}
        title={modal.title}
        message={modal.message}
        type={modal.type}
        isConfirm={modal.isConfirm}
      />
    </div>
  );
}

export default SupervisorReviewCLPage;
