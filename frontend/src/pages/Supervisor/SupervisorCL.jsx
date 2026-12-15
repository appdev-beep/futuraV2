import React from 'react';
import { MagnifyingGlassIcon, XMarkIcon, ChevronRightIcon } from '@heroicons/react/24/outline';
import { StatCard, SectionHeader, EmptyState, LoadingState, Th, Td } from '../../components/DashboardUI';
import {
  BTN_ROW,
  BTN_ROW_DANGER,
  TABLE,
  TABLE_WRAP,
  TBODY,
  THEAD,
  TR,
  statusBadgeClass,
} from '../../components/dashboardStyles';

function CLTable({ data, goTo, onDelete }) {
  return (
    <div className={TABLE_WRAP}>
      <div className="overflow-x-auto">
      <table className={TABLE}>
        <thead className={THEAD}>
          <tr>
            <Th>CL ID</Th>
            <Th>Employee</Th>
            <Th>Employee ID</Th>
            <Th>Department</Th>
            <Th>Position</Th>
            <Th>Final Score</Th>
            <Th>Status</Th>
            <Th>Submitted At</Th>
            <Th className="text-right">Actions</Th>
          </tr>
        </thead>

        <tbody className={TBODY}>
          {data.map((item, idx) => (
            <tr key={`${item.id}-${idx}`} className={TR}>
              <Td className="font-medium text-gray-800">{item.id}</Td>
              <Td className="text-gray-800">{item.employee_name}</Td>
              <Td>{item.employee_id || item.employee_code}</Td>
              <Td>{item.department_name}</Td>
              <Td>{item.position_title}</Td>
              <Td className="tabular-nums">{(() => {
                // Prefer backend-provided total_score (score at creation) when available
                if (item.total_score != null) return Number(item.total_score).toFixed(2);

                // Calculate the final score exactly like in the detailed view
                // Sum up (score * weight) for all competencies
                let totalScore = 0;
                let totalWeight = 0;
                
                // Check if we have competency items in various possible formats
                const competencyItems = item.items || item.competencies || item.competency_items || [];
                
                if (Array.isArray(competencyItems) && competencyItems.length > 0) {
                  competencyItems.forEach(comp => {
                    const score = parseFloat(comp.score || comp.assigned_level || comp.level || 0);
                    const weight = parseFloat(comp.weight || 0);
                    
                    if (weight > 0) {
                      totalScore += (score * weight) / 100;
                      totalWeight += weight;
                    }
                  });
                  
                  if (totalWeight > 0) {
                    return totalScore.toFixed(2);
                  }
                }
                
                // Fallback to any pre-calculated score
                if (item.total_final_score) return Number(item.total_final_score).toFixed(2);
                if (item.final_score) return Number(item.final_score).toFixed(2);
                if (item.calculated_final_score) return Number(item.calculated_final_score).toFixed(2);
                
                return '0.00';
              })()}</Td>
              <Td>
                <span className={statusBadgeClass(item.status)}>
                {item.status === 'PENDING_AM' ? 'For Assistant Manager Review' :
                 item.status === 'PENDING_MANAGER' ? 'For Manager Approval' :
                 item.status === 'PENDING_HR' ? 'For HR Approval' :
                 item.status === 'PENDING_EMPLOYEE' ? 'For Employee Approval' :
                 item.status === 'PENDING_SUPERVISOR' ? 'For Supervisor Approval' :
                 item.status === 'APPROVED' ? 'Approved' :
                 item.status === 'CYCLE_COMPLETED' ? 'Cycle Completed' :
                 item.status === 'RETURNED' ? 'Returned for Review' :
                 item.status === 'REJECTED' ? 'Rejected' :
                 item.status === 'FOR_COMPLETION' ? 'For Completion' :
                 item.status === 'DRAFT' ? (item.awaiting_approval_from ? `Returned from ${item.awaiting_approval_from.replace('PENDING_', '').replace(/_/g, ' ')}` : 'Draft - Not Submitted') :
                 item.status}
                </span>
              </Td>
              <Td className="whitespace-nowrap text-gray-500">{item.submitted_at ? new Date(item.submitted_at).toLocaleString() : '-'}</Td>

              <Td className="text-right">
                <div className="flex flex-wrap justify-end gap-2">
                  <button
                    onClick={() => goTo(`/cl/supervisor/review/${item.id}`)}
                    className={BTN_ROW}
                  >
                    Review
                  </button>

                  <button
                    onClick={() => onDelete(item.id)}
                    className={BTN_ROW_DANGER}
                  >
                    Delete
                  </button>
                </div>
              </Td>
            </tr>
          ))}
        </tbody>
      </table>
      </div>
    </div>
  );
}

export default function SupervisorCL({
  loading,
  summary,
  activeLabel,
  activeSection,
  paginatedData,
  currentPage,
  setCurrentPage,
  itemsPerPage,
  setItemsPerPage,
  totalItems,
  handleDeleteCL,
  goTo,
}) {
  return (
    <>
      {loading && <LoadingState />}

      <section className="mb-8 grid grid-cols-1 gap-4 @xl:grid-cols-3">
        <StatCard label="Competency Levelling for approval" value={summary.clPending} gradientClass="from-yellow-400 to-orange-500" />
        <StatCard label="Returned Competency Levelling" value={summary.clReturned} gradientClass="from-red-400 to-red-600" />
        <StatCard label="Approved Competency Levelling" value={summary.clApproved} gradientClass="from-emerald-400 to-emerald-700" />
      </section>

      <section>
        <SectionHeader title={activeLabel} />

        {activeSection === 'ALL' ? (
          <div>
            {paginatedData.length === 0 ? (
              <EmptyState title="No employees in this status." />
            ) : (
              <>
                <CLTable data={paginatedData} goTo={goTo} onDelete={handleDeleteCL} showSection={true} />
                <Pagination 
                  currentPage={currentPage}
                  setCurrentPage={setCurrentPage}
                  totalItems={totalItems}
                  itemsPerPage={itemsPerPage}
                  setItemsPerPage={setItemsPerPage}
                />
              </>
            )}
          </div>
        ) : (
          (() => {
            const items = paginatedData;
            if (items.length === 0) {
              return <EmptyState title="No employees in this status." />;
            }
            return (
              <>
                <CLTable data={items} goTo={goTo} onDelete={handleDeleteCL} />
                <Pagination 
                  currentPage={currentPage}
                  setCurrentPage={setCurrentPage}
                  totalItems={totalItems}
                  itemsPerPage={itemsPerPage}
                  setItemsPerPage={setItemsPerPage}
                />
              </>
            );
          })()
        )}
      </section>
    </>
  );
}

function Pagination({ 
  currentPage, 
  setCurrentPage, 
  totalItems, 
  itemsPerPage, 
  setItemsPerPage 
}) {
  const totalPages = Math.ceil(totalItems / itemsPerPage);
  
  const getPageNumbers = () => {
    const pages = [];
    const showEllipsis = totalPages > 7;
    
    if (!showEllipsis) {
      for (let i = 1; i <= totalPages; i++) {
        pages.push(i);
      }
    } else {
      if (currentPage <= 4) {
        for (let i = 1; i <= 5; i++) pages.push(i);
        pages.push('...');
        pages.push(totalPages);
      } else if (currentPage >= totalPages - 3) {
        pages.push(1);
        pages.push('...');
        for (let i = totalPages - 4; i <= totalPages; i++) pages.push(i);
      } else {
        pages.push(1);
        pages.push('...');
        for (let i = currentPage - 1; i <= currentPage + 1; i++) pages.push(i);
        pages.push('...');
        pages.push(totalPages);
      }
    }
    return pages;
  };
  
  if (totalPages <= 1) return null;
  
  return (
    <div className="mt-4 flex flex-col items-center justify-between gap-3 rounded-lg border border-gray-200 bg-white px-4 py-3 sm:flex-row">
      <div className="flex flex-wrap items-center gap-2 text-sm text-gray-500">
        <span>Show</span>
        <select 
          value={itemsPerPage} 
          onChange={(e) => {
            setItemsPerPage(Number(e.target.value));
            setCurrentPage(1);
          }}
          aria-label="Rows per page"
          className="h-8 rounded-md border border-gray-300 bg-white px-2 text-sm text-gray-800 focus:border-blue-600 focus:outline-none focus:ring-3 focus:ring-blue-600/15"
        >
          <option value={5}>5</option>
          <option value={10}>10</option>
          <option value={20}>20</option>
          <option value={50}>50</option>
        </select>
        <span>entries</span>
        <span className="sm:ml-4">Showing {((currentPage - 1) * itemsPerPage) + 1} to {Math.min(currentPage * itemsPerPage, totalItems)} of {totalItems} entries</span>
      </div>
      
      <div className="flex items-center gap-1">
        <button
          onClick={() => setCurrentPage(currentPage - 1)}
          disabled={currentPage === 1}
          className={BTN_ROW}
        >
          Previous
        </button>
        
        {getPageNumbers().map((page, index) => (
          page === '...' ? (
            <span key={index} className="px-2 py-1 text-gray-500">...</span>
          ) : (
            <button
              key={page}
              onClick={() => setCurrentPage(page)}
              aria-current={currentPage === page ? 'page' : undefined}
              className={`h-8 min-w-8 rounded-md px-2 text-xs font-medium tabular-nums transition-colors duration-150 ${
                currentPage === page
                  ? 'bg-blue-50 text-blue-600'
                  : 'text-gray-600 hover:bg-gray-100 hover:text-gray-800'
              }`}
            >
              {page}
            </button>
          )
        ))}
        
        <button
          onClick={() => setCurrentPage(currentPage + 1)}
          disabled={currentPage === totalPages}
          className={BTN_ROW}
        >
          Next
        </button>
      </div>
    </div>
  );
}
