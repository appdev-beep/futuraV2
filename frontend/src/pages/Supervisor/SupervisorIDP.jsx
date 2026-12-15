import React from 'react';
import { useNavigate } from 'react-router-dom';
import { apiRequest } from '../../api/client';
import { StatCard, SectionHeader, EmptyState, Th, Td } from '../../components/DashboardUI';
import { BTN_ROW, BTN_ROW_DANGER, TABLE, TABLE_WRAP, TBODY, THEAD, TR, statusBadgeClass } from '../../components/dashboardStyles';

// Format timestamps consistently for HR display (local time): YYYY-MM-DD HH:mm:ss
function formatTimestamp(value) {
  if (!value) return 'N/A';
  const date = typeof value === 'number' ? new Date(value) : new Date(String(value));
  if (isNaN(date.getTime())) return 'N/A';

  const pad = (n) => String(n).padStart(2, '0');
  const year = date.getFullYear();
  const month = pad(date.getMonth() + 1);
  const day = pad(date.getDate());
  const hours = pad(date.getHours());
  const minutes = pad(date.getMinutes());
  const seconds = pad(date.getSeconds());

  return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`;
}

export default function SupervisorIDP({ idpSummary, idpByStatus, activeIDPSection, IDP_STATUS_SECTIONS, refreshIDPs }) {
  const navigate = useNavigate();

  // Delete handler (supervisor owner may delete even if in approval)
  async function handleDeleteIDP(idpId) {
    if (!window.confirm('Are you sure you want to delete this IDP? This action cannot be undone.')) return;
    try {
      // Use apiRequest to ensure correct base URL and headers
        await apiRequest(`/api/idp/${idpId}`, { method: 'DELETE' });
        alert('IDP deleted successfully.');
        if (typeof refreshIDPs === 'function') refreshIDPs();
    } catch (err) {
      alert('Failed to delete IDP.');
      console.error(err);
    }
  }

  // Filtered IDP list for the selected section
  let filteredIDPs = [];
  if (activeIDPSection === 'ALL') {
    filteredIDPs = Object.values(idpByStatus || {}).flat();
  } else {
    filteredIDPs = idpByStatus?.[activeIDPSection] || [];
  }

  return (
    <>
      <section className="mb-8 grid grid-cols-2 gap-4 @2xl:grid-cols-3 @5xl:grid-cols-5">
        <StatCard label="IDP drafts" value={idpSummary.idpDrafts} gradientClass="from-purple-400 to-purple-600" />
        <StatCard label="For IDP creation" value={idpSummary.idpCreation} gradientClass="from-blue-400 to-blue-600" />
        <StatCard label="IDP for approval" value={idpSummary.idpPending} gradientClass="from-yellow-400 to-orange-500" />
        <StatCard label="IDP returns" value={idpSummary.idpReturned} gradientClass="from-red-400 to-red-600" />
        <StatCard label="Cycle completed" value={idpSummary.idpCycleCompleted} gradientClass="from-emerald-400 to-emerald-700" />
      </section>

      {/* IDP By Status Table (filtered) */}
      <section className="mb-6">
        <SectionHeader
          title={activeIDPSection === 'ALL'
            ? 'All IDPs'
            : (IDP_STATUS_SECTIONS.find(s => s.key === activeIDPSection)?.label || activeIDPSection.replace(/_/g, ' '))}
        />
        {filteredIDPs.length === 0 ? (
          <EmptyState title="No IDPs in this section." />
        ) : (
          <div className={TABLE_WRAP}>
          <div className="overflow-x-auto">
            <table className={TABLE}>
              <thead className={THEAD}>
                <tr>
                  <Th>IDP ID</Th>
                  <Th>Employee ID</Th>
                  <Th>Name</Th>
                  <Th>Department</Th>
                  <Th>Position</Th>
                  <Th>Submitted At</Th>
                  <Th>Status</Th>
                  <Th className="text-right">Actions</Th>
                </tr>
              </thead>
              <tbody className={TBODY}>
                {filteredIDPs.map((idp) => (
                  <tr key={idp.id} className={TR}>
                    <Td className="whitespace-nowrap font-medium text-gray-800">{idp.id}</Td>
                    <Td className="whitespace-nowrap">{idp.employee_code || idp.employee_id || 'N/A'}</Td>
                    <Td className="whitespace-nowrap text-gray-800">{idp.employee_name || 'N/A'}</Td>
                    <Td className="whitespace-nowrap">{idp.department_name || idp.department || (idp.department_id ? `Dept #${idp.department_id}` : 'N/A')}</Td>
                    <Td className="whitespace-nowrap">{idp.position_title || idp.position || (idp.position_id ? `Position #${idp.position_id}` : 'N/A')}</Td>
                    <Td className="whitespace-nowrap text-gray-500">{formatTimestamp(idp.submitted_at || idp.created_at)}</Td>
                    <Td className="whitespace-nowrap"><span className={statusBadgeClass(idp.status)}>{idp.status || 'N/A'}</span></Td>
                    <Td className="whitespace-nowrap text-right">
                      <div className="flex justify-end gap-2">
                      <button
                        onClick={() => navigate(`/supervisor/idp/${idp.id}`)}
                        className={BTN_ROW}
                      >
                        View
                      </button>
                      {(idp.status === 'DRAFT' || Number(idp.supervisor_id) === Number(localStorage.getItem('user') ? JSON.parse(localStorage.getItem('user')).id : -1)) && (
                        <button
                          onClick={() => handleDeleteIDP(idp.id)}
                          className={BTN_ROW_DANGER}
                        >
                          Delete
                        </button>
                      )}
                      </div>
                    </Td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          </div>
        )}
      </section>
    </>
  );
}
