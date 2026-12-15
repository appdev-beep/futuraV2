// src/pages/Manager/ManagerDashboard.jsx
import { useEffect, useMemo, useState, Fragment } from 'react';
import { apiRequest } from '../../api/client';
import { displayStatus } from '../../utils/statusHelper';
import { RoleSwitcher } from '../../components';
import {
  ClipboardDocumentCheckIcon,
  CheckCircleIcon,
  XCircleIcon,
  ArrowRightOnRectangleIcon,
  BellIcon,
  Squares2X2Icon,
  ClockIcon,
  PencilSquareIcon,
  BookOpenIcon,
  UsersIcon,
  MagnifyingGlassIcon,
  ListBulletIcon,
  InformationCircleIcon,
  ArrowLeftIcon,
  UserIcon,
  BriefcaseIcon,
  ChevronDownIcon,
  ChevronRightIcon,
  ExclamationTriangleIcon,
  XMarkIcon,
  CalendarDaysIcon,
  ArrowDownTrayIcon,
} from '@heroicons/react/24/outline';
import {
  SidebarShell,
  SidebarBrand,
  MenuButton,
  PanelShortcuts,
  PanelHeader,
  StatCard,
  SectionHeader,
  EmptyState,
  FilterTabs,
  ModuleTag,
  Spinner,
  LoadingState,
  Dialog,
  Th,
  Td,
} from '../../components/DashboardUI';
import {
  ALERT_ERROR,
  ALERT_SUCCESS,
  BADGE,
  BADGE_TONES,
  BTN_DANGER,
  BTN_LINK,
  BTN_PRIMARY,
  BTN_ROW,
  BTN_SECONDARY,
  CARD,
  INPUT,
  LABEL,
  LOGOUT_BUTTON_BLUE,
  RIGHT_PANEL,
  SECTION_TITLE,
  SELECT,
  SUBSECTION_TITLE,
  TABLE,
  TABLE_WRAP,
  TBODY,
  THEAD,
  TR,
  navItemClass,
  notificationItemClass,
  statusBadgeClass,
} from '../../components/dashboardStyles';
import {
  COMPLETION_STATUS_OPTIONS,
  DEVELOPMENT_TYPES,
  CRAYON_COLORS,
  SCORING_GUIDE,
} from '../Shared/idpConstants';

// Only these roles can access Manager dashboard
const MANAGER_ROLES = ['Manager', 'HR', 'Admin'];

// Read-only value box and textarea used by the IDP views (local: not in the shared kit).
const READONLY_FIELD = 'rounded-md border border-gray-200 bg-gray-50 px-3 py-2 text-sm text-gray-800';
const TEXTAREA =
  'block w-full resize-none rounded-md border border-gray-300 bg-white px-3 py-2 text-sm text-gray-800 placeholder:text-gray-400 ' +
  'transition-colors duration-150 hover:border-gray-400 focus:border-blue-600 focus:outline-none focus:ring-3 focus:ring-blue-600/15';

// Header filter toggle (date filter); colours are added per state.
const FILTER_TOGGLE =
  'inline-flex h-9 items-center justify-center gap-2 rounded-md border px-4 text-sm font-medium transition-colors duration-150 ' +
  'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-600';

// Sidebar helpers for the grouped CL / IDP navigation.
const NAV_FOCUS = 'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white';
const NAV_GROUP_LABEL = 'mb-1 mt-2 px-3 text-[11px] font-semibold uppercase tracking-wide text-blue-200';

function groupNavItemClass(active) {
  return (
    `flex w-full items-center gap-3 rounded-md px-3 py-2.5 text-left text-sm font-medium transition-colors duration-150 ${NAV_FOCUS} ` +
    (active ? 'bg-blue-700 text-white' : 'text-blue-100 hover:bg-blue-800 hover:text-white')
  );
}

function subNavItemClass(active) {
  return (
    `flex w-full items-center justify-between gap-2 rounded-md px-3 py-2 text-left text-xs font-medium transition-colors duration-150 ${NAV_FOCUS} ` +
    (active ? 'bg-blue-700 text-white' : 'text-blue-100 hover:bg-blue-800 hover:text-white')
  );
}

function navToggleClass(open) {
  return (
    `flex w-full items-center justify-between gap-2 rounded-md px-3 py-2 text-left text-xs font-medium transition-colors duration-150 ${NAV_FOCUS} ` +
    (open ? 'text-white' : 'text-blue-100 hover:bg-blue-800 hover:text-white')
  );
}

function NavCount({ count, active = false }) {
  return (
    <span
      className={`shrink-0 rounded-full px-2 py-0.5 text-[10px] font-semibold tabular-nums ${
        active ? 'bg-blue-600 text-white' : 'bg-blue-700 text-white'
      }`}
    >
      {count}
    </span>
  );
}

// IDPTable Component for rendering IDP lists
function IDPTable({ data, openIdpView }) {
  return (
    <div className={TABLE_WRAP}>
      <div className="overflow-x-auto">
        <table className={TABLE}>
          <thead className={THEAD}>
            <tr>
              <Th>IDP No.</Th>
              <Th>Employee</Th>
              <Th>Supervisor</Th>
              <Th>Status</Th>
              <Th>Created At</Th>
              <Th className="text-right">Actions</Th>
            </tr>
          </thead>
          <tbody className={TBODY}>
            {data.map((idp) => (
              <tr key={idp.id} className={TR}>
                <Td className="whitespace-nowrap font-medium text-gray-800">#{idp.id}</Td>
                <Td className="whitespace-nowrap">
                  <div className="font-medium text-gray-800">{idp.employee_name}</div>
                  <div className="text-xs text-gray-500">{idp.employee_position}</div>
                </Td>
                <Td className="whitespace-nowrap">{idp.supervisor_name}</Td>
                <Td className="whitespace-nowrap">
                  <span className={statusBadgeClass(idp.status)}>
                    {displayStatus(idp.status)}
                  </span>
                </Td>
                <Td className="whitespace-nowrap text-gray-500">
                  {new Date(idp.created_at).toLocaleDateString()}
                </Td>
                <Td className="whitespace-nowrap text-right">
                  <button
                    type="button"
                    onClick={() => openIdpView(idp)}
                    className={BTN_ROW}
                  >
                    View
                  </button>
                </Td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}




// Dynamically build CL status sections based on department.has_am
const getCLStatusSections = (department) => {
  const sections = [
    { key: 'pending', label: 'For Approval by Manager', icon: ClockIcon },
    { key: 'returned', label: 'Returned to Supervisor', icon: PencilSquareIcon },
    { key: 'approved', label: 'Approved by Manager', icon: CheckCircleIcon },
    { key: 'department', label: 'Department CL Tracking', icon: Squares2X2Icon },
  ];
  if (department && department.has_am) {
    // Insert AM section before Manager
    sections.splice(1, 0, { key: 'pending_am', label: 'For Approval by Assistant Manager', icon: ClockIcon });
  }
  return sections;
};

function ManagerDashboard({ isAMDashboard = false } = {}) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const [summary, setSummary] = useState({
    clPending: 0,
    clInProgress: 0,
    clApproved: 0,
    clReturned: 0,
  });

  const [pendingCL, setPendingCL] = useState([]);
  const [allCL, setAllCL] = useState([]);
  const [departmentCLs, setDepartmentCLs] = useState([]); // All CLs in department for tracking
  const [activeSection, setActiveSection] = useState('pending'); // 'pending', 'approved', 'returned', 'all', 'department', 'employees'
  const [departmentStatusFilter, setDepartmentStatusFilter] = useState('ALL'); // Filter for department tracking
  const [employees, setEmployees] = useState([]); // All employees in department
  const [supervisors, setSupervisors] = useState([]); // All supervisors in department
  const [selectedEmployee, setSelectedEmployee] = useState('ALL');
  const [employeeSearchTerm, setEmployeeSearchTerm] = useState('');
  // Date search state (restore from Supervisor dashboard)
  const [dateSearch, setDateSearch] = useState({ startDate: '', endDate: '', enabled: false });
  const [showDateSearch, setShowDateSearch] = useState(false);

  const [_expandedSupervisors, _setExpandedSupervisors] = useState({}); // Track which supervisors are expanded
  const [selectedSupervisorId, _setSelectedSupervisorId] = useState(null); // Selected supervisor to view employees
  const [_searchQuery, _setSearchQuery] = useState(''); // Search for employees
  const [viewMode, setViewMode] = useState('grid'); // 'grid' or 'list'
  const [hasCompetenciesOnly, setHasCompetenciesOnly] = useState(false); // Filter: only employees with competencies
  // ✅ NEW: notifications + recent actions (right sidebar)
  const [notifications, setNotifications] = useState([]);
  const [recentActions, setRecentActions] = useState([]);
  const [notificationFilter, setNotificationFilter] = useState('ALL'); // 'ALL', 'CL', 'IDP'
  const [recentFilter, setRecentFilter] = useState('ALL'); // 'ALL', 'CL', 'IDP'

  const [notificationModalState, setNotificationModalState] = useState({
    open: false,
    notification: null,
  });

  const [profileModalOpen, setProfileModalOpen] = useState(false);
  const [employeeInputFocused, setEmployeeInputFocused] = useState(false);
  const [showEmployeeSuggestions, setShowEmployeeSuggestions] = useState(false);
  const [activeSuggestionIndex, setActiveSuggestionIndex] = useState(-1);

  // Export modal/state for CSV export (used by header Export CSV)
  const [exportModal, setExportModal] = useState({ open: false, loading: false, startDate: '', endDate: '', module: 'CL', selectedStatus: 'ALL', employee: 'ALL' });

  const [showFullNotifications, setShowFullNotifications] = useState(false);
  const [showFullRecentActions, setShowFullRecentActions] = useState(false);

  // Supervisor sidebar state
  const [showClAction, setShowClAction] = useState(false);
  const [_showClInReview, _setShowClInReview] = useState(false);
  const [showIdpAction, setShowIdpAction] = useState(false);
  const [showIdpInReview, setShowIdpInReview] = useState(false);
  const [navOpen, setNavOpen] = useState(false); // mobile/tablet nav drawer

  // Department info for dynamic AM section
  const [department, setDepartment] = useState(null);
  // Fetch department info for the user
  useEffect(() => {
    if (!user) return;
    async function fetchDepartment() {
      try {
        const departments = await apiRequest('/api/lookup/departments');
        const dept = departments.find((d) => d.id === user.department_id);
        setDepartment(dept || null);
      } catch {
        setDepartment(null);
      }
    }
    fetchDepartment();
  }, [user]);

  // Only these roles can access Manager dashboard
  // If AM dashboard, restrict to AM role

  // ==========================
  // AUTH GUARD & LOAD USER
  // ==========================
  useEffect(() => {
    const stored = localStorage.getItem('user');
    if (!stored) {
      window.location.href = '/futura/login';
      return;
    }

    const parsed = JSON.parse(stored);
    // Multi-role aware: check every role the user holds, not just the primary.
    const myRoles = Array.isArray(parsed.roles) && parsed.roles.length ? parsed.roles : [parsed.role];
    if (isAMDashboard) {
      if (!myRoles.includes('AM')) {
        window.location.href = '/';
        return;
      }
    } else {
      if (!myRoles.some((r) => MANAGER_ROLES.includes(r))) {
        window.location.href = '/';
        return;
      }
    }

    setUser(parsed);
  }, [isAMDashboard]);

  // Helper: open IDP view in full page (using CreateIDPPage with viewOnly mode)
  function openIdpView(idp) {
    const path = isAMDashboard ? `/futura/am/idp/${idp.id}` : `/futura/manager/idp/${idp.id}`;
    window.location.href = `${path}?viewOnly=true`;
  }

  function _closeIdpView() {
    // No longer needed - navigation handles closing
  }

  // Helper components for IDP modal
  function TextBox({ value }) {
    return (
      <div className={READONLY_FIELD}>
        {value || 'N/A'}
      </div>
    );
  }

  function Field({ label, children }) {
    return (
      <div>
        <span className={LABEL}>{label}</span>
        {children}
      </div>
    );
  }

  function _areaColor(area) {
    const safe = CRAYON_COLORS && typeof CRAYON_COLORS === 'object' ? CRAYON_COLORS : {};
    if (safe[area]) return safe[area];

    const key = String(area || 'Other');
    const palette = [
      { bg: 'bg-indigo-50', text: 'text-indigo-700', border: 'border-indigo-100', dot: 'bg-indigo-400' },
      { bg: 'bg-rose-50', text: 'text-rose-700', border: 'border-rose-100', dot: 'bg-rose-400' },
      { bg: 'bg-amber-50', text: 'text-amber-700', border: 'border-amber-100', dot: 'bg-amber-400' },
      { bg: 'bg-emerald-50', text: 'text-emerald-700', border: 'border-emerald-100', dot: 'bg-emerald-400' },
      { bg: 'bg-sky-50', text: 'text-sky-700', border: 'border-sky-100', dot: 'bg-sky-400' },
    ];
    let hash = 0;
    for (let i = 0; i < key.length; i++) hash = (hash * 31 + key.charCodeAt(i)) % 100000;
    return palette[hash % palette.length];
  }

  function _getCompetencyCompletionStatus(item) {
    const mainActivities = (item.development_activity && typeof item.development_activity === 'object') 
      ? [item.development_activity] 
      : (item.developmentActivities || []);
    const extraTables = item.extraTables || [];
    const activityType = mainActivities[0]?.type?.toLowerCase();
    
    let totalActivities = 0;
    let completedActivities = 0;
    
    if (activityType === 'education') {
      totalActivities = mainActivities.length;
      completedActivities = mainActivities.filter(a => 
        a.completionStatus === 'Completed' || a.status === 'Completed'
      ).length;
    } else if (activityType === 'experience' || activityType === 'exposure') {
      totalActivities = extraTables.length;
      completedActivities = extraTables.filter(t => 
        t.completionStatus === 'Completed' || t.status === 'Completed'
      ).length;
    } else {
      totalActivities = mainActivities.length;
      completedActivities = mainActivities.filter(a => 
        a.completionStatus === 'Completed' || a.status === 'Completed'
      ).length;
    }
    
    return {
      completed: completedActivities,
      total: totalActivities,
      percentage: totalActivities > 0 ? Math.round((completedActivities / totalActivities) * 100) : 0,
    };
  }

  function closeNotificationModal() {
    setNotificationModalState({ open: false, notification: null });
  }

  // ==========================
  // LOAD DASHBOARD DATA
  // ==========================
  useEffect(() => {
    if (!user) return;

    async function loadDashboard() {
      try {
        let clSummary, clPending, clAll, deptCLs;
        if (isAMDashboard) {
          [clSummary, clPending, clAll, deptCLs] = await Promise.all([
            apiRequest('/api/cl/am/summary'),
            apiRequest('/api/cl/am/pending'),
            apiRequest('/api/cl/am/all'),
            apiRequest('/api/cl/am/department'),
          ]);
        } else {
          [clSummary, clPending, clAll, deptCLs] = await Promise.all([
            apiRequest('/api/cl/manager/summary'),
            apiRequest('/api/cl/manager/pending'),
            apiRequest('/api/cl/manager/all'),
            apiRequest('/api/cl/manager/department'),
          ]);
        }

        // Compute summary counts from fetched lists as a reliable fallback
        const computedPending = (clPending || []).length;
        const computedApproved = (clAll || []).filter(i => i.manager_decision === 'APPROVED').length;
        const computedReturned = (clAll || []).filter(i => i.manager_decision === 'RETURNED').length;
        const computedInProgress = (clAll || []).filter(i => !i.manager_decision || i.manager_decision === 'PENDING').length;

        setSummary({
          clPending: typeof clSummary?.clPending === 'number' ? clSummary.clPending : computedPending,
          clInProgress: typeof clSummary?.clInProgress === 'number' ? clSummary.clInProgress : computedInProgress,
          clApproved: typeof clSummary?.clApproved === 'number' ? clSummary.clApproved : computedApproved,
          clReturned: typeof clSummary?.clReturned === 'number' ? clSummary.clReturned : computedReturned,
        });

        setPendingCL(clPending || []);
        setAllCL(clAll || []);
        setDepartmentCLs(deptCLs || []);

        // Fetch users and filter by assignment to avoid calling non-existent assigned endpoints
        let deptEmployees = [];
        try {
          const allUsers = await apiRequest('/api/users');
          // Get supervisors in the department
          const deptSupervisors = (allUsers || []).filter(
            u => u.department_id === user.department_id &&
                 (Array.isArray(u.roles) && u.roles.length ? u.roles : [u.role]).includes('Supervisor')
          );
          setSupervisors(deptSupervisors);

          // For AM/Manager dashboards, prefer users explicitly assigned to the current AM/Manager
          if (isAMDashboard) {
            deptEmployees = (allUsers || []).filter(u => String(u.am_id) === String(user.id));
            if (!deptEmployees || deptEmployees.length === 0) {
              deptEmployees = (allUsers || []).filter(
                u => u.department_id === user.department_id &&
                     (Array.isArray(u.roles) && u.roles.length ? u.roles : [u.role]).includes('Employee')
              );
            }
          } else {
            deptEmployees = (allUsers || []).filter(u => String(u.manager_id) === String(user.id));
            if (!deptEmployees || deptEmployees.length === 0) {
              deptEmployees = (allUsers || []).filter(
                u => u.department_id === user.department_id &&
                     (Array.isArray(u.roles) && u.roles.length ? u.roles : [u.role]).includes('Employee')
              );
            }
          }
        } catch {
          deptEmployees = [];
        }

        // Ensure deptEmployees only contains employees assigned to this AM/Manager
        if (isAMDashboard) {
          deptEmployees = (deptEmployees || []).filter(u => String(u.am_id) === String(user.id));
        } else {
          deptEmployees = (deptEmployees || []).filter(u => String(u.manager_id) === String(user.id));
        }

        // Enrich with competency data (preserve previous enrichment behavior)
        const enriched = await Promise.all(
          (deptEmployees || []).map(async (emp) => {
            try {
              const resp = await apiRequest(`/api/cl/employee/${emp.id}/competencies`);
              const competencyCount = (resp?.competencies || []).length;

              const histResp = await apiRequest(`/api/cl/employee/${emp.id}/history`);
              const histArr = Array.isArray(histResp) ? histResp : (histResp?.history || []);
              const historyCount = histArr.length;
              const latestCL = histArr.length > 0 ? histArr[0] : null;

              return {
                ...emp,
                competencyCount,
                historyCount,
                latestCL,
              };
            } catch {
              return { ...emp, competencyCount: 0, historyCount: 0, latestCL: null };
            }
          })
        );

        setEmployees(enriched);
        // Ensure we have a user list for mapping supervisor IDs to names
        let allUsers = [];
        try {
          allUsers = await apiRequest('/api/users');
        } catch {
          // ignore - mapping will fallback to ids
          allUsers = [];
        }
        const userMap = {};
        (allUsers || []).forEach(u => {
          const display = u.name || u.full_name || ((u.first_name || '') + ' ' + (u.last_name || '')).trim() || u.employee_id || u.id;
          userMap[u.id] = display;
        });

        const mapCLsToNames = (arr) => (arr || []).map(item => ({
          ...item,
          supervisor_name: item.supervisor_name || item.supervisor || userMap[item.supervisor_id] || ''
        }));

        setPendingCL(mapCLsToNames(clPending || []));
        setAllCL(mapCLsToNames(clAll || []));
        setDepartmentCLs(mapCLsToNames(deptCLs || []));
      } catch (err) {
        console.error(err);
        setError(isAMDashboard ? 'Failed to load Assistant Manager dashboard data.' : 'Failed to load Manager dashboard data.');
      } finally {
        setLoading(false);
      }
    }

    loadDashboard();
  }, [user, isAMDashboard]);

  // ==========================
  // LOAD NOTIFICATIONS (polling)
  // ==========================
  useEffect(() => {
    if (!user) return;

    let timer;

    async function loadNotifications() {
      try {
        const endpoint = notificationFilter === 'ALL'
          ? '/api/notifications'
          : `/api/notifications?module=${notificationFilter}`;
        const data = await apiRequest(endpoint);
        setNotifications(data || []);
      } catch (err) {
        console.error('Failed to load notifications', err);
      }
    }

    loadNotifications();
    timer = setInterval(loadNotifications, 15000);

    return () => clearInterval(timer);
  }, [user, notificationFilter]);

  // ==========================
  // LOAD RECENT ACTIONS
  // ==========================
  useEffect(() => {
    if (!user) return;

    async function loadRecentActions() {
      try {
        const endpoint = recentFilter === 'ALL'
          ? '/api/recent-actions'
          : `/api/recent-actions?module=${recentFilter}`;
        const data = await apiRequest(endpoint);
        setRecentActions(data || []);
      } catch (err) {
        console.error('Failed to load recent actions', err);
      }
    }

    loadRecentActions();
  }, [user, recentFilter]);

  // ==========================
  // HELPERS
  // ==========================
  function logout() {
    localStorage.clear();
    window.location.href = '/futura/login';
  }

  function goTo(url) {
    // For AM dashboard, rewrite review links to AM review page
    if (isAMDashboard && url.startsWith('/futura/cl/submissions/')) {
      const id = url.split('/').pop();
      url = `/futura/cl/am/review/${id}`;
    }
    const currentPath = window.location.pathname;
    const targetPath = url.split('?')[0];
    // If already on the target page, just reload data instead of full refresh
    if (currentPath === targetPath) {
      window.location.reload();
      return;
    }
    window.location.href = url;
  }

  async function handleNotificationClick(n) {
    // Mark notification as read
    try {
      const token = localStorage.getItem('token');
      await fetch(`${import.meta.env.VITE_API_BASE_URL}/api/notifications/${n.id}/read`, {
        method: 'PATCH',
        headers: {
          'Authorization': `Bearer ${token}`
        }
      });
      // Reload notifications to update the list
      const data = await apiRequest('/api/notifications');
      setNotifications(data || []);
    } catch (err) {
      console.error('Failed to mark notification as read:', err);
    }
    
    setNotificationModalState({
      open: true,
      notification: n,
    });
  }

  async function handleMarkAllAsRead() {
    try {
      await apiRequest('/api/notifications/mark-all-read', { method: 'PATCH' });
      // Reload notifications to update UI
      const data = await apiRequest('/api/notifications');
      setNotifications(data || []);
    } catch (err) {
      console.error('Failed to mark all notifications as read:', err);
    }
  }

  async function handleRecentActionClick(action) {
    // If action is a deletion, show when it was deleted
    if (action.title && action.title.toLowerCase().includes('deleted')) {
      alert(`${action.title}\n\n${action.description || ''}\n\nDeleted at: ${new Date(action.created_at).toLocaleString()}`);
      return;
    }
    
    // Check if we're staying on the same page
    const url = action.url || '/manager';
    const currentPath = window.location.pathname;
    const targetPath = url.split('?')[0];
    
    if (currentPath === targetPath) {
      // Just close modal and stay on current page
      return;
    }
    
    // Navigate to different page
    const separator = url.includes('?') ? '&' : '?';
    window.location.href = `${url}${separator}viewOnly=true`;
  }

  // Date search helpers (copied from Supervisor behavior)
  function clearDateSearch() {
    setDateSearch({ startDate: '', endDate: '', enabled: false });
    setShowDateSearch(false);
  }

  function applyDateSearch() {
    if (dateSearch.startDate || dateSearch.endDate) {
      setDateSearch(prev => ({ ...prev, enabled: true }));
    }
  }

  function openExportModal() {
    const today = new Date().toISOString().split('T')[0];
    const thirtyDaysAgo = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0];
    setExportModal({ open: true, loading: false, startDate: thirtyDaysAgo, endDate: today, module: 'CL', selectedStatus: 'ALL', employee: selectedEmployee });
  }

  function closeExportModal() {
    setExportModal({ open: false, loading: false, startDate: '', endDate: '', module: 'CL', selectedStatus: 'ALL', employee: 'ALL' });
  }

  async function handleExportCSV() {
    const { startDate, endDate, module, selectedStatus, employee } = exportModal;
    if (!startDate || !endDate) {
      alert('Please select both start and end dates');
      return;
    }
    if (new Date(startDate) > new Date(endDate)) {
      alert('Start date must be before end date');
      return;
    }

    try {
      setExportModal(prev => ({ ...prev, loading: true }));
      const queryParams = new URLSearchParams({ startDate, endDate });
      if (selectedStatus !== 'ALL') queryParams.set('status', selectedStatus);
      if (employee !== 'ALL') queryParams.set('employee_id', employee);

      // Choose endpoint depending on AM vs Manager
      const _endpointBase = isAMDashboard ? '/api' : '/api';
      const endpoint = module === 'CL'
        ? (isAMDashboard ? '/api/cl/am/export' : '/api/cl/manager/export')
        : (isAMDashboard ? '/api/idp/am/export' : '/api/idp/manager/export');

      const response = await fetch(`${import.meta.env.VITE_API_BASE_URL}${endpoint}?${queryParams}`, {
        headers: { 'Authorization': `Bearer ${localStorage.getItem('token')}` }
      });

      if (!response.ok) {
        let errorMessage = 'Export failed';
        try { const error = await response.json(); errorMessage = error.message || errorMessage; } catch { /* ignore */ }
        throw new Error(errorMessage);
      }

      const csvData = await response.text();
      const blob = new Blob([csvData], { type: 'text/csv;charset=utf-8;' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      const employeeLabel = employee !== 'ALL'
        ? (employees.find(emp => String(emp.employee_id) === String(employee) || String(emp.employee_code) === String(employee) || String(emp.id) === String(employee))?.name || 'Employee')
        : 'AllEmployees';
      a.download = `${module}_Export_${employeeLabel}_${startDate}_${endDate}.csv`;
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      URL.revokeObjectURL(url);
      closeExportModal();
    } catch (error) {
      console.error('Export failed:', error);
      alert('Export failed: ' + (error.message || error));
    } finally {
      setExportModal(prev => ({ ...prev, loading: false }));
    }
  }

  async function proceedToNotificationLink(n) {
    setNotificationModalState({ open: false, notification: null });
    
    try {
      if (n?.id) {
        await apiRequest(`/api/notifications/${n.id}/read`, { method: 'PATCH' });
        // Reload notifications to update UI
        const data = await apiRequest('/api/notifications');
        setNotifications(data || []);
      }
    } catch (err) {
      console.error('Failed to mark notification as read', err);
    }
    
    // Check if we're staying on the same page
    const url = n?.url || '/manager';
    const currentPath = window.location.pathname;
    const targetPath = url.split('?')[0];
    
    if (currentPath === targetPath) {
      // Stay on current page without refresh
      return;
    }
    
    // Navigate to different page
    window.location.href = url;
  }

  const unreadCount = useMemo(() => {
    return (notifications || []).filter(
      (n) => String(n.status || '').toLowerCase() === 'unread'
    ).length;
  }, [notifications]);

  // Apply selected supervisor / employee / search / date filters to a flat CL list
  const applyCLFilters = (items) => {
    let results = items || [];
    // Filter by supervisor if selected
    if (selectedSupervisorId) {
      results = results.filter(item => {
        if (item.supervisor_id === selectedSupervisorId) return true;
        const emp = employees.find(e => e.id === item.employee_id);
        return emp && emp.supervisor_id === selectedSupervisorId;
      });
    }

    // Helper to compare item -> employee identity across possible fields
    const matchesEmployee = (item, val) => {
      if (!val && val !== 0) return false;
      const v = String(val).toLowerCase();
      return (String(item.employee_id || '').toLowerCase() === v)
        || (String(item.employee_code || '').toLowerCase() === v)
        || (String(item.employee?.id || '').toLowerCase() === v);
    };

    // Employee filter: selectedEmployee overrides search
    if (selectedEmployee && selectedEmployee !== 'ALL') {
      results = results.filter(item => matchesEmployee(item, selectedEmployee));
    } else if (employeeSearchTerm && employeeSearchTerm.trim()) {
      const search = employeeSearchTerm.toLowerCase().trim();
      const emp = employees.find(emp => ((emp.name || '').toLowerCase().includes(search) || (emp.employee_id || '').toLowerCase().includes(search) || (emp.employee_code || '').toLowerCase().includes(search)));
      if (emp) {
        // match by any identifier (id, employee_id, employee_code)
        const keys = [String(emp.id), String(emp.employee_id || ''), String(emp.employee_code || '')];
        results = results.filter(item => keys.some(k => matchesEmployee(item, k)));
      } else {
        results = results.filter(item => (item.employee_name || '').toLowerCase().includes(search) || String(item.employee_id || '').toLowerCase().includes(search) || String(item.employee_code || '').toLowerCase().includes(search));
      }
    }

    // Apply date filtering if enabled
    if (dateSearch && dateSearch.enabled && (dateSearch.startDate || dateSearch.endDate)) {
      const startDate = dateSearch.startDate ? new Date(dateSearch.startDate) : null;
      const endDate = dateSearch.endDate ? new Date(dateSearch.endDate + 'T23:59:59') : null;
      results = results.filter(item => {
        const itemDate = new Date(item.created_at || item.submitted_at || item.updated_at || Date.now());
        if (startDate && itemDate < startDate) return false;
        if (endDate && itemDate > endDate) return false;
        return true;
      });
    }

    return results;
  };

  const filteredPendingCL = applyCLFilters(pendingCL);
  const approvedCLs = applyCLFilters(allCL.filter(item => item.manager_decision === 'APPROVED'));
  // Only show returned CLs that are still in DRAFT status (not yet resubmitted)
  const returnedCLs = applyCLFilters(allCL.filter(item => item.manager_decision === 'RETURNED' && item.status === 'DRAFT'));

  // Filter department CLs by status and supervisor (if selected)
  const filteredDepartmentCLs = useMemo(() => {
    // Apply same employee + supervisor + date filters as other CL lists, then filter by department status
    let items = applyCLFilters(departmentCLs || []);
    if (departmentStatusFilter === 'ALL') return items;
    return items.filter(item => item.status === departmentStatusFilter);
  }, [departmentCLs, departmentStatusFilter, selectedSupervisorId, selectedEmployee, employeeSearchTerm, employees, dateSearch, applyCLFilters]);

  const sectionCounts = useMemo(() => {
    return {
      pending: filteredPendingCL.length,
      approved: approvedCLs.length,
      returned: returnedCLs.length,
      department: filteredDepartmentCLs.length,
      all: filteredPendingCL.length + approvedCLs.length + returnedCLs.length,
    };
  }, [filteredPendingCL, approvedCLs, returnedCLs, filteredDepartmentCLs]);


  // Dynamically build CL status sections based on department
  const CL_STATUS_SECTIONS = useMemo(() => {
    return getCLStatusSections(department);
  }, [department]);

  const activeSectionLabel = useMemo(() => {
    const supervisor = supervisors.find(s => s.id === selectedSupervisorId);
    const supervisorSuffix = supervisor ? ` (${supervisor.name})` : '';
    if (activeSection === 'all') return `All Competency Levelings${supervisorSuffix}`;
    if (activeSection === 'idp_all') return `All IDPs${supervisorSuffix}`;
    if (activeSection === 'idp_pending_am') return `For Approval by AM${supervisorSuffix}`;
    if (activeSection === 'idp_pending_manager') return `For Approval by Manager${supervisorSuffix}`;
    if (activeSection === 'idp_pending_hr') return `For Approval by HR${supervisorSuffix}`;
    if (activeSection === 'idp_for_completion') return `For Completion${supervisorSuffix}`;
    if (activeSection === 'idp_approved') return isAMDashboard ? `Assistant Manager Approved IDPs${supervisorSuffix}` : `Manager Approved IDPs${supervisorSuffix}`;
    if (activeSection === 'idp_cycle_completed') return `Cycle Completed IDPs${supervisorSuffix}`;
    // AM-specific overrides for CL labels
    if (isAMDashboard) {
      if (activeSection === 'pending') return `For Approval by Assistant Manager${supervisorSuffix}`;
      if (activeSection === 'approved') return `Approved by Assistant Manager${supervisorSuffix}`;
    }
    const section = CL_STATUS_SECTIONS.find(s => s.key === activeSection);
    if (section) return `${section.label}${supervisorSuffix}`;
    return `Competency Levelings${supervisorSuffix}`;
  }, [activeSection, CL_STATUS_SECTIONS, isAMDashboard, selectedSupervisorId, supervisors]);

  // Fetch pending IDPs for manager
  const [pendingIDPs, setPendingIDPs] = useState([]);
  useEffect(() => {
    if (!user) return;
    async function fetchPendingIDPs() {
      try {
        // Fetch grouped IDPs for the manager so we can display approved/completed items
        const endpoint = isAMDashboard ? '/api/idp/am/pending' : '/api/idp/manager/grouped';
        const grouped = await apiRequest(endpoint);
        // Flatten grouped object into an array for existing UI consumers
        const all = grouped ? Object.values(grouped).flat() : [];
        setPendingIDPs(all || []);
      } catch (err) {
        console.error('Error fetching manager IDPs grouped:', err);
      }
    }
    fetchPendingIDPs();
  }, [user, isAMDashboard]);

  // IDP status mapping - use pending IDPs as source
  const idpByStatus = useMemo(() => {
    return {
      pending_am: (pendingIDPs || []).filter(i => i.status === 'PENDING_AM'),
      pending_manager: (pendingIDPs || []).filter(i => i.status === 'PENDING_MANAGER'),
      pending_hr: (pendingIDPs || []).filter(i => i.status === 'PENDING_HR'),
      for_completion: (pendingIDPs || []).filter(i => i.status === 'FOR_COMPLETION'),
      // pending employee acknowledgement (manager-approved)
      pending_employee: (pendingIDPs || []).filter(i => i.status === 'PENDING_EMPLOYEE'),
      // alias for UI section 'Approved' (manager-approved items pending employee ack)
      approved: (pendingIDPs || []).filter(i => i.status === 'PENDING_EMPLOYEE'),
      // final cycle completed
      cycle_completed: (pendingIDPs || []).filter(i => i.status === 'CYCLE_COMPLETED'),
    };
  }, [pendingIDPs]);

  // Filter IDPs by selected supervisor
  const filteredIDPsByStatus = useMemo(() => {
    const base = Object.keys(idpByStatus).reduce((acc, key) => {
      acc[key] = (idpByStatus[key] || []).slice();
      return acc;
    }, {});

    // Apply supervisor filter if present
    if (selectedSupervisorId) {
      for (const k of Object.keys(base)) {
        base[k] = base[k].filter(i => i.supervisor_id === selectedSupervisorId);
      }
    }

    // Apply employee filtering (selectedEmployee or search term)
    const applyEmployeeFilter = (items) => {
      let results = items;
      const matchesEmployee = (item, val) => {
        if (!val && val !== 0) return false;
        const v = String(val).toLowerCase();
        return (String(item.employee_id || '').toLowerCase() === v)
          || (String(item.employee_code || '').toLowerCase() === v)
          || (String(item.employee?.id || '').toLowerCase() === v);
      };

      if (selectedEmployee && selectedEmployee !== 'ALL') {
        return results.filter(item => matchesEmployee(item, selectedEmployee));
      }
      if (employeeSearchTerm && employeeSearchTerm.trim()) {
        const search = employeeSearchTerm.toLowerCase().trim();
        const emp = employees.find(emp => ((emp.name || '').toLowerCase().includes(search) || (emp.employee_id || '').toLowerCase().includes(search) || (emp.employee_code || '').toLowerCase().includes(search)));
        if (emp) {
          const keys = [String(emp.id), String(emp.employee_id || ''), String(emp.employee_code || '')];
          return results.filter(item => keys.some(k => matchesEmployee(item, k)));
        }
        return results.filter(item => (item.employee_name || '').toLowerCase().includes(search) || String(item.employee_id || '').toLowerCase().includes(search) || String(item.employee_code || '').toLowerCase().includes(search));
      }
      return results;
    };

    // Apply date filter to a list of items when dateSearch is enabled
    const applyDateFilter = (items) => {
      if (!(dateSearch && dateSearch.enabled && (dateSearch.startDate || dateSearch.endDate))) return items;
      const startDate = dateSearch.startDate ? new Date(dateSearch.startDate) : null;
      const endDate = dateSearch.endDate ? new Date(dateSearch.endDate + 'T23:59:59') : null;
      return (items || []).filter(item => {
        const itemDate = new Date(item.created_at || item.submitted_at || item.updated_at || Date.now());
        if (startDate && itemDate < startDate) return false;
        if (endDate && itemDate > endDate) return false;
        return true;
      });
    };

    return {
      pending_am: applyDateFilter(applyEmployeeFilter(base.pending_am || [])),
      pending_manager: applyDateFilter(applyEmployeeFilter(base.pending_manager || [])),
      pending_hr: applyDateFilter(applyEmployeeFilter(base.pending_hr || [])),
      for_completion: applyDateFilter(applyEmployeeFilter(base.for_completion || [])),
      pending_employee: applyDateFilter(applyEmployeeFilter(base.pending_employee || [])),
      approved: applyDateFilter(applyEmployeeFilter(base.approved || [])),
      cycle_completed: applyDateFilter(applyEmployeeFilter(base.cycle_completed || [])),
    };
  }, [idpByStatus, selectedSupervisorId, selectedEmployee, employeeSearchTerm, employees, dateSearch]);

  const idpSectionCounts = useMemo(() => {
    return {
      pending_am: filteredIDPsByStatus.pending_am.length,
      pending_manager: filteredIDPsByStatus.pending_manager.length,
      pending_hr: filteredIDPsByStatus.pending_hr.length,
      for_completion: filteredIDPsByStatus.for_completion.length,
      pending_employee: (filteredIDPsByStatus.pending_employee || []).length,
      approved: filteredIDPsByStatus.approved.length,
      cycle_completed: filteredIDPsByStatus.cycle_completed.length,
      all: Object.values(filteredIDPsByStatus).reduce((sum, arr) => sum + (arr ? arr.length : 0), 0),
    };
  }, [filteredIDPsByStatus]);

  // IDP summary derived from idpSectionCounts
  const idpSummary = useMemo(() => {
    return {
      pending: isAMDashboard ? (idpSectionCounts.pending_am || 0) : (idpSectionCounts.pending_manager || 0),
      returned: 0,
      approved: idpSectionCounts.approved || 0,
    };
  }, [idpSectionCounts, isAMDashboard]);

  const filteredPendingIDPs = useMemo(() => {
    let results = (pendingIDPs || []).slice();

    if (selectedSupervisorId) {
      results = results.filter(idp => idp.supervisor_id === selectedSupervisorId);
    }

    // Employee filter
    const matchesEmployee = (item, val) => {
      if (!val && val !== 0) return false;
      const v = String(val).toLowerCase();
      return (String(item.employee_id || '').toLowerCase() === v)
        || (String(item.employee_code || '').toLowerCase() === v)
        || (String(item.employee?.id || '').toLowerCase() === v);
    };

    if (selectedEmployee && selectedEmployee !== 'ALL') {
      results = results.filter(item => matchesEmployee(item, selectedEmployee));
    } else if (employeeSearchTerm && employeeSearchTerm.trim()) {
      const search = employeeSearchTerm.toLowerCase().trim();
      const emp = employees.find(emp => ((emp.name || '').toLowerCase().includes(search) || (emp.employee_id || '').toLowerCase().includes(search) || (emp.employee_code || '').toLowerCase().includes(search)));
      if (emp) {
        const keys = [String(emp.id), String(emp.employee_id || ''), String(emp.employee_code || '')];
        results = results.filter(item => keys.some(k => matchesEmployee(item, k)));
      } else {
        results = results.filter(item => (item.employee_name || '').toLowerCase().includes(search) || String(item.employee_id || '').toLowerCase().includes(search) || String(item.employee_code || '').toLowerCase().includes(search));
      }
    }

    // Date filter
    if (dateSearch && dateSearch.enabled && (dateSearch.startDate || dateSearch.endDate)) {
      const startDate = dateSearch.startDate ? new Date(dateSearch.startDate) : null;
      const endDate = dateSearch.endDate ? new Date(dateSearch.endDate + 'T23:59:59') : null;
      results = results.filter(item => {
        const itemDate = new Date(item.created_at || item.submitted_at || item.updated_at || Date.now());
        if (startDate && itemDate < startDate) return false;
        if (endDate && itemDate > endDate) return false;
        return true;
      });
    }

    return results;
  }, [pendingIDPs, selectedSupervisorId, selectedEmployee, employeeSearchTerm, employees, dateSearch]);

  const selectedSupervisor = useMemo(() => {
    return supervisors.find(s => s.id === selectedSupervisorId);
  }, [supervisors, selectedSupervisorId]);

  // Compute employee suggestions for autocomplete (max 8)
  const employeeSuggestions = useMemo(() => {
    if (!employeeSearchTerm || !employeeInputFocused) return [];
    const q = employeeSearchTerm.toLowerCase().trim();
    if (!q) return [];
    return (employees || []).filter(emp => (
      (emp.name || emp.full_name || '').toLowerCase().includes(q) ||
      String(emp.employee_id || '').toLowerCase().includes(q) ||
      String(emp.employee_code || '').toLowerCase().includes(q)
    )).slice(0, 8);
  }, [employeeSearchTerm, employees, employeeInputFocused]);

  if (!user) return null;

  const filteredEmployeeName = selectedEmployee !== 'ALL'
    ? (employees.find(emp => String(emp.employee_id) === String(selectedEmployee) || String(emp.employee_code) === String(selectedEmployee) || String(emp.id) === String(selectedEmployee))?.name || selectedEmployee)
    : null;
  const pendingHeading = isAMDashboard ? 'For Approval by Assistant Manager' : 'For Approval by Manager';
  const approvedHeading = isAMDashboard ? 'Approved by Assistant Manager' : 'Approved by Manager';

  return (
    <div className="flex h-screen bg-white text-gray-800">
      {/* LEFT SIDEBAR - Navigation */}
      <SidebarShell
        tone="blue"
        open={navOpen}
        onClose={() => setNavOpen(false)}
        label={isAMDashboard ? 'Assistant Manager navigation' : 'Manager navigation'}
      >
        <SidebarBrand tone="blue" subtitle={user.role} onClose={() => setNavOpen(false)} />

        <nav className="no-scrollbar flex-1 space-y-6 overflow-y-auto p-3">
          {(isAMDashboard || user.role === 'Manager') && (
            <button
              type="button"
              data-nav-item
              onClick={() => setActiveSection('employees')}
              aria-current={activeSection === 'employees' ? 'page' : undefined}
              className={navItemClass(activeSection === 'employees', 'blue')}
            >
              <UsersIcon className="h-5 w-5 shrink-0" aria-hidden="true" />
              <span>My Employees</span>
            </button>
          )}

          {/* Competency Leveling */}
          <div className="space-y-1">
            <button
              type="button"
              data-nav-item
              onClick={() => setActiveSection('all')}
              className={groupNavItemClass(activeSection.startsWith('all') || activeSection.startsWith('pending'))}
            >
              <ClipboardDocumentCheckIcon className="h-5 w-5 shrink-0" aria-hidden="true" />
              <span>Competency Leveling</span>
            </button>

            <div>
              <p className={NAV_GROUP_LABEL}>CL Sections</p>
              <button
                type="button"
                data-nav-item
                onClick={() => setActiveSection('all')}
                aria-current={activeSection === 'all' ? 'page' : undefined}
                className={subNavItemClass(activeSection === 'all')}
              >
                <span className="flex items-center gap-2">
                  <Squares2X2Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                  All
                </span>
                <NavCount count={sectionCounts.all || 0} active={activeSection === 'all'} />
              </button>
              {/* Grouped: Action Required */}
              <div className="mt-1 space-y-1">
                <button
                  type="button"
                  onClick={() => setShowClAction((v) => !v)}
                  aria-expanded={showClAction}
                  className={navToggleClass(showClAction)}
                >
                  <span className="flex items-center gap-2">
                    {(showClAction ? <ChevronDownIcon className="h-4 w-4 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-4 w-4 shrink-0" aria-hidden="true" />)}
                    <ExclamationTriangleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    Action Required
                  </span>
                  <NavCount count={sectionCounts.pending || 0} />
                </button>
                {showClAction && (
                  <div className="ml-4 space-y-1 border-l border-blue-800 pl-2">
                    <button
                      type="button"
                      data-nav-item
                      onClick={() => setActiveSection('pending')}
                      aria-current={activeSection === 'pending' ? 'page' : undefined}
                      className={subNavItemClass(activeSection === 'pending')}
                    >
                      <span className="flex items-center gap-2">
                        <ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                        {isAMDashboard ? 'For Approval by Assistant Manager' : 'For Approval by Manager'}
                      </span>
                      <NavCount count={sectionCounts.pending || 0} active={activeSection === 'pending'} />
                    </button>
                    <button
                      type="button"
                      data-nav-item
                      onClick={() => setActiveSection('returned')}
                      aria-current={activeSection === 'returned' ? 'page' : undefined}
                      className={subNavItemClass(activeSection === 'returned')}
                    >
                      <span className="flex items-center gap-2"><PencilSquareIcon className="h-4 w-4 shrink-0" aria-hidden="true" />Returned for Review</span>
                      <NavCount count={sectionCounts.returned || 0} active={activeSection === 'returned'} />
                    </button>
                  </div>
                )}

                {/* Grouped: Approved */}
                <button
                  type="button"
                  data-nav-item
                  onClick={() => setActiveSection('approved')}
                  aria-current={activeSection === 'approved' ? 'page' : undefined}
                  className={subNavItemClass(activeSection === 'approved')}
                >
                  <span className="flex items-center gap-2"><CheckCircleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />Approved</span>
                  <NavCount count={sectionCounts.approved || 0} active={activeSection === 'approved'} />
                </button>

                {/* Department Tracking */}
                <button
                  type="button"
                  data-nav-item
                  onClick={() => setActiveSection('department')}
                  aria-current={activeSection === 'department' ? 'page' : undefined}
                  className={subNavItemClass(activeSection === 'department')}
                >
                  <span className="flex items-center gap-2"><Squares2X2Icon className="h-4 w-4 shrink-0" aria-hidden="true" />Department CL Tracking</span>
                  <NavCount count={sectionCounts.department || 0} active={activeSection === 'department'} />
                </button>
              </div>
            </div>
          </div>

          {/* IDP */}
          <div className="space-y-1">
            <button
              type="button"
              data-nav-item
              onClick={() => setActiveSection('idp_all')}
              className={groupNavItemClass(activeSection.startsWith('idp'))}
            >
              <BookOpenIcon className="h-5 w-5 shrink-0" aria-hidden="true" />
              <span>IDP Leveling</span>
            </button>
            <div>
              <p className={NAV_GROUP_LABEL}>IDP Sections</p>
              <button
                type="button"
                data-nav-item
                onClick={() => setActiveSection('idp_all')}
                aria-current={activeSection === 'idp_all' ? 'page' : undefined}
                className={subNavItemClass(activeSection === 'idp_all')}
              >
                <span className="flex items-center gap-2">
                  <Squares2X2Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                  All IDPs
                </span>
                <NavCount count={idpSectionCounts.all || 0} active={activeSection === 'idp_all'} />
              </button>
              <div className="mt-1 space-y-1">
                {/* Action Required */}
                <button
                  type="button"
                  onClick={() => setShowIdpAction((v) => !v)}
                  aria-expanded={showIdpAction}
                  className={navToggleClass(showIdpAction)}
                >
                  <span className="flex items-center gap-2">
                    {(showIdpAction ? <ChevronDownIcon className="h-4 w-4 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-4 w-4 shrink-0" aria-hidden="true" />)}
                    <ExclamationTriangleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    Action Required
                  </span>
                  <NavCount count={isAMDashboard ? (idpSectionCounts.pending_am || 0) : (idpSectionCounts.pending_manager || 0)} />
                </button>
                {showIdpAction && (
                  <div className="ml-4 space-y-1 border-l border-blue-800 pl-2">
                    {isAMDashboard ? (
                      <Fragment>
                        <button
                          type="button"
                          data-nav-item
                          onClick={() => setActiveSection('idp_pending_am')}
                          aria-current={activeSection === 'idp_pending_am' ? 'page' : undefined}
                          className={subNavItemClass(activeSection === 'idp_pending_am')}
                        >
                          <span className="flex items-center gap-2"><ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by Assistant Manager</span>
                          <NavCount count={idpSectionCounts.pending_am || 0} active={activeSection === 'idp_pending_am'} />
                        </button>
                      </Fragment>
                    ) : (
                      <button
                        type="button"
                        data-nav-item
                        onClick={() => setActiveSection('idp_pending_manager')}
                        aria-current={activeSection === 'idp_pending_manager' ? 'page' : undefined}
                        className={subNavItemClass(activeSection === 'idp_pending_manager')}
                      >
                        <span className="flex items-center gap-2"><ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by Manager</span>
                        <NavCount count={idpSectionCounts.pending_manager || 0} active={activeSection === 'idp_pending_manager'} />
                      </button>
                    )}
                  </div>
                )}

                {/* In Review */}
                <button
                  type="button"
                  onClick={() => setShowIdpInReview((v) => !v)}
                  aria-expanded={showIdpInReview}
                  className={navToggleClass(showIdpInReview)}
                >
                  <span className="flex items-center gap-2">
                    {(showIdpInReview ? <ChevronDownIcon className="h-4 w-4 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-4 w-4 shrink-0" aria-hidden="true" />)}
                    <ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    In Review
                  </span>
                  <NavCount count={idpSectionCounts.pending_hr || 0} />
                </button>
                {showIdpInReview && (
                  <div className="ml-4 space-y-1 border-l border-blue-800 pl-2">
                    {isAMDashboard && (
                      <button
                        type="button"
                        data-nav-item
                        onClick={() => setActiveSection('idp_pending_manager')}
                        aria-current={activeSection === 'idp_pending_manager' ? 'page' : undefined}
                        className={subNavItemClass(activeSection === 'idp_pending_manager')}
                      >
                        <span className="flex items-center gap-2"><ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by Manager</span>
                        <NavCount count={idpSectionCounts.pending_manager || 0} active={activeSection === 'idp_pending_manager'} />
                      </button>
                    )}
                    <button
                      type="button"
                      data-nav-item
                      onClick={() => setActiveSection('idp_pending_employee')}
                      aria-current={activeSection === 'idp_pending_employee' ? 'page' : undefined}
                      className={subNavItemClass(activeSection === 'idp_pending_employee')}
                    >
                      <span className="flex items-center gap-2"><UserIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by Employee</span>
                      <NavCount count={idpSectionCounts.pending_employee || 0} active={activeSection === 'idp_pending_employee'} />
                    </button>
                    <button
                      type="button"
                      data-nav-item
                      onClick={() => setActiveSection('idp_pending_hr')}
                      aria-current={activeSection === 'idp_pending_hr' ? 'page' : undefined}
                      className={subNavItemClass(activeSection === 'idp_pending_hr')}
                    >
                      <span className="flex items-center gap-2"><BriefcaseIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by HR</span>
                      <NavCount count={idpSectionCounts.pending_hr || 0} active={activeSection === 'idp_pending_hr'} />
                    </button>
                    <button
                      type="button"
                      data-nav-item
                      onClick={() => setActiveSection('idp_for_completion')}
                      aria-current={activeSection === 'idp_for_completion' ? 'page' : undefined}
                      className={subNavItemClass(activeSection === 'idp_for_completion')}
                    >
                      <span className="flex items-center gap-2"><PencilSquareIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Completion</span>
                      <NavCount count={idpSectionCounts.for_completion || 0} active={activeSection === 'idp_for_completion'} />
                    </button>
                  </div>
                )}

                {/* Approved */}
                <button
                  type="button"
                  data-nav-item
                  onClick={() => setActiveSection('idp_approved')}
                  aria-current={activeSection === 'idp_approved' ? 'page' : undefined}
                  className={subNavItemClass(activeSection === 'idp_approved')}
                >
                  <span className="flex items-center gap-2"><CheckCircleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />Approved</span>
                  <NavCount count={idpSectionCounts.approved || 0} active={activeSection === 'idp_approved'} />
                </button>

                {/* Cycle Completed */}
                <button
                  type="button"
                  data-nav-item
                  onClick={() => setActiveSection('idp_cycle_completed')}
                  aria-current={activeSection === 'idp_cycle_completed' ? 'page' : undefined}
                  className={subNavItemClass(activeSection === 'idp_cycle_completed')}
                >
                  <span className="flex items-center gap-2"><CheckCircleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />Cycle Completed</span>
                  <NavCount count={idpSectionCounts.cycle_completed || 0} active={activeSection === 'idp_cycle_completed'} />
                </button>
              </div>
            </div>
          </div>
        </nav>

        <div className="border-t border-blue-800 p-3">
          <button type="button" onClick={logout} className={LOGOUT_BUTTON_BLUE}>
            <ArrowRightOnRectangleIcon className="h-5 w-5 shrink-0" aria-hidden="true" />
            <span>Logout</span>
          </button>
        </div>
      </SidebarShell>

      {/* MAIN CONTENT */}
      <main className="min-w-0 flex-1 overflow-y-auto bg-white">
        {/* Top navbar */}
        <header className="sticky top-0 z-30 flex h-16 items-center justify-between gap-4 border-b border-gray-200 bg-white px-4 sm:px-6 lg:px-8">
          <div className="flex min-w-0 items-center gap-3">
            <MenuButton onClick={() => setNavOpen(true)} />
            <h1 className="truncate text-lg font-bold leading-tight text-gray-800 sm:text-xl">
              {isAMDashboard ? 'Assistant Manager Dashboard' : 'Manager Dashboard'}
            </h1>
          </div>

          <div className="flex shrink-0 items-center gap-2 sm:gap-3">
            <PanelShortcuts
              unreadCount={unreadCount}
              onNotifications={() => setShowFullNotifications(true)}
              onRecentActions={() => setShowFullRecentActions(true)}
            />
            <RoleSwitcher />
            <span className="hidden h-8 w-px bg-gray-200 sm:block" aria-hidden="true" />
            <button
              type="button"
              onClick={() => setProfileModalOpen(true)}
              title="View profile"
              aria-label={`View profile: ${user.name}, ID ${user.employee_id}`}
              className="flex items-center gap-3 rounded-md py-1 pl-1 pr-1 text-left transition-colors duration-150 hover:bg-gray-50 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-600 sm:pl-2"
            >
              <span className="hidden min-w-0 text-right sm:block">
                <span className="block max-w-[14rem] truncate text-sm font-medium leading-5 text-gray-800">{user.name}</span>
                <span className="block text-xs leading-4 text-gray-500">ID: {user.employee_id}</span>
              </span>
              <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-blue-900 text-xs font-semibold text-white">
                {user && user.name ? (
                  user.name.split(' ').map(n => n[0]).slice(0, 2).join('').toUpperCase()
                ) : (
                  <UserIcon className="h-5 w-5" aria-hidden="true" />
                )}
              </span>
            </button>
          </div>
        </header>

        <div className="@container px-4 py-6 sm:px-6 lg:px-8">
          {/* Page actions */}
          <div className="mb-6 flex flex-wrap items-center justify-end gap-2 sm:gap-3">
            <button
              type="button"
              onClick={() => setShowDateSearch(!showDateSearch)}
              aria-pressed={dateSearch.enabled}
              className={`${FILTER_TOGGLE} ${dateSearch.enabled ? 'border-blue-600/40 bg-blue-50 text-blue-600' : 'border-gray-200 bg-white text-gray-800 hover:bg-gray-50'}`}
            >
              <CalendarDaysIcon className="h-4 w-4" aria-hidden="true" />
              {dateSearch.enabled ? 'Date filter active' : 'Search by date'}
            </button>

            <div className="relative w-full sm:w-64">
              <label htmlFor="mgr-employee-search" className="sr-only">Search employee</label>
              <input
                id="mgr-employee-search"
                type="text"
                autoComplete="off"
                placeholder={filteredEmployeeName ? `Filtered: ${filteredEmployeeName}` : 'Search employee...'}
                value={employeeSearchTerm}
                onChange={(e) => { setEmployeeSearchTerm(e.target.value); if (selectedEmployee !== 'ALL') setSelectedEmployee('ALL'); }}
                onFocus={() => { setEmployeeInputFocused(true); setShowEmployeeSuggestions(true); }}
                onBlur={() => { setTimeout(() => { setEmployeeInputFocused(false); setShowEmployeeSuggestions(false); setActiveSuggestionIndex(-1); }, 150); }}
                onKeyDown={(e) => {
                  // Arrow navigation and enter to select
                  if (!showEmployeeSuggestions) return;
                  if (e.key === 'ArrowDown') {
                    e.preventDefault();
                    setActiveSuggestionIndex((i) => Math.min(i + 1, (employeeSuggestions.length || 0) - 1));
                  } else if (e.key === 'ArrowUp') {
                    e.preventDefault();
                    setActiveSuggestionIndex((i) => Math.max(i - 1, 0));
                  } else if (e.key === 'Enter') {
                    if (activeSuggestionIndex >= 0 && employeeSuggestions[activeSuggestionIndex]) {
                      const emp = employeeSuggestions[activeSuggestionIndex];
                      setEmployeeSearchTerm(emp.name || emp.full_name || '');
                      setSelectedEmployee(emp.id || emp.employee_id || emp.employee_code || 'ALL');
                      setShowEmployeeSuggestions(false);
                      setActiveSuggestionIndex(-1);
                      e.preventDefault();
                    }
                  } else if (e.key === 'Escape') {
                    setShowEmployeeSuggestions(false);
                    setActiveSuggestionIndex(-1);
                  }
                }}
                className={`${INPUT} pl-9 pr-9`}
              />
              <MagnifyingGlassIcon className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400" aria-hidden="true" />
              {(employeeSearchTerm || selectedEmployee !== 'ALL') && (
                <button
                  type="button"
                  onClick={() => { setEmployeeSearchTerm(''); setSelectedEmployee('ALL'); setShowEmployeeSuggestions(false); }}
                  className="absolute right-1.5 top-1/2 flex h-6 w-6 -translate-y-1/2 items-center justify-center rounded text-gray-400 transition-colors duration-150 hover:bg-gray-100 hover:text-gray-800"
                  title="Clear"
                  aria-label="Clear employee filter"
                >
                  <XMarkIcon className="h-4 w-4" aria-hidden="true" />
                </button>
              )}

              {/* Autocomplete suggestions */}
              {showEmployeeSuggestions && employeeSuggestions.length > 0 && (
                <div className="absolute z-50 mt-1 max-h-56 w-full overflow-auto rounded-md border border-gray-200 bg-white py-1 shadow-md">
                  {employeeSuggestions.map((emp, idx) => (
                    <button
                      key={emp.id || emp.employee_id || idx}
                      type="button"
                      onMouseDown={(e) => { /* use onMouseDown to avoid blur before click */
                        e.preventDefault();
                        setEmployeeSearchTerm(emp.name || emp.full_name || '');
                        setSelectedEmployee(emp.id || emp.employee_id || emp.employee_code || 'ALL');
                        setShowEmployeeSuggestions(false);
                        setActiveSuggestionIndex(-1);
                      }}
                      className={`w-full px-3 py-2 text-left text-sm transition-colors duration-150 hover:bg-gray-50 ${idx === activeSuggestionIndex ? 'bg-gray-100' : ''}`}
                    >
                      <div className="font-medium text-gray-800">{emp.name || emp.full_name || emp.employee_id || emp.employee_code}</div>
                      <div className="text-xs text-gray-500">{emp.employee_id ? `ID: ${emp.employee_id}` : ''} {emp.employee_code ? ` • Code: ${emp.employee_code}` : ''}</div>
                    </button>
                  ))}
                </div>
              )}
            </div>

            <button type="button" onClick={openExportModal} className={BTN_PRIMARY}>
              <ArrowDownTrayIcon className="h-4 w-4" aria-hidden="true" />
              Export CSV
            </button>
          </div>

          {/* Date Search Panel */}
          {showDateSearch && (
            <div className={`mb-6 ${CARD} p-5`}>
              <div className="mb-4 flex items-center justify-between gap-3">
                <h3 className={`flex items-center gap-2 ${SUBSECTION_TITLE}`}>
                  <CalendarDaysIcon className="h-5 w-5 text-gray-400" aria-hidden="true" />
                  Search records by date range
                </h3>
                <button
                  type="button"
                  onClick={() => setShowDateSearch(false)}
                  aria-label="Close date search"
                  className="flex h-8 w-8 items-center justify-center rounded-md text-gray-400 transition-colors duration-150 hover:bg-gray-100 hover:text-gray-800"
                >
                  <XMarkIcon className="h-5 w-5" aria-hidden="true" />
                </button>
              </div>

              <div className="grid grid-cols-1 items-end gap-4 md:grid-cols-2 lg:grid-cols-4">
                <div>
                  <label htmlFor="mgr-date-start" className={LABEL}>Start date</label>
                  <input id="mgr-date-start" type="date" value={dateSearch.startDate} onChange={(e) => setDateSearch(prev => ({ ...prev, startDate: e.target.value }))} className={INPUT} max={dateSearch.endDate || new Date().toISOString().split('T')[0]} />
                </div>

                <div>
                  <label htmlFor="mgr-date-end" className={LABEL}>End date</label>
                  <input id="mgr-date-end" type="date" value={dateSearch.endDate} onChange={(e) => setDateSearch(prev => ({ ...prev, endDate: e.target.value }))} className={INPUT} min={dateSearch.startDate} max={new Date().toISOString().split('T')[0]} />
                </div>

                <div className="flex flex-wrap items-center gap-2 md:col-span-2">
                  <button type="button" onClick={() => { setDateSearch(prev => ({ ...prev, enabled: false })); setShowDateSearch(false); }} className={BTN_SECONDARY}>Cancel</button>
                  <button type="button" onClick={() => { applyDateSearch(); setShowDateSearch(false); }} className={BTN_PRIMARY}>Apply</button>
                  <button type="button" onClick={() => clearDateSearch()} className={BTN_SECONDARY}>Clear</button>
                </div>
              </div>
            </div>
          )}

          {error && <div className={`mb-6 ${ALERT_ERROR}`} role="alert">{error}</div>}
          {loading && <div className={`mb-6 ${CARD}`}><LoadingState label="Loading dashboard…" /></div>}

          {/* SUMMARY CARDS (hidden when viewing My Employees) */}
          {activeSection !== 'employees' && (
            <section className="mb-8 grid grid-cols-1 gap-4 @xl:grid-cols-3" aria-label="Summary">
              <StatCard
                label={pendingHeading}
                value={(idpSectionCounts && (idpSectionCounts.all || 0) > 0) ? idpSummary.pending : summary.clPending}
                icon={ClockIcon}
                gradientClass="from-yellow-400 to-orange-500"
              />
              <StatCard
                label="Returned to Supervisor"
                value={summary.clReturned}
                icon={XCircleIcon}
                gradientClass="from-red-400 to-red-600"
              />
              <StatCard
                label={approvedHeading}
                value={summary.clApproved}
                icon={CheckCircleIcon}
                gradientClass="from-emerald-400 to-emerald-700"
              />
            </section>
          )}

          {/* CONDITIONAL CONTENT BASED ON SECTION */}
          <section>
            <SectionHeader title={activeSection === 'pending' ? pendingHeading : activeSectionLabel} />

            {activeSection === 'all' ? (
              <Fragment>
                {/* Pending Section */}

                {filteredPendingCL.length > 0 && (
                  <div className="mb-8">
                    <SectionHeader as="h3" className="mb-3" title={pendingHeading} />
                    <PendingTable data={filteredPendingCL} goTo={goTo} isAMDashboard={isAMDashboard} />
                  </div>
                )}

                {/* Returned Section */}
                {returnedCLs.length > 0 && (
                  <div className="mb-8">
                    <SectionHeader as="h3" className="mb-3" title="Returned to Supervisor" />
                    <HistoryTable data={returnedCLs} goTo={goTo} isAMDashboard={isAMDashboard} />
                  </div>
                )}

                {/* Approved Section */}
                {approvedCLs.length > 0 && (
                  <div className="mb-8">
                    <SectionHeader as="h3" className="mb-3" title={approvedHeading} />
                    <HistoryTable data={approvedCLs} goTo={goTo} isAMDashboard={isAMDashboard} />
                  </div>
                )}

                {pendingCL.length === 0 && returnedCLs.length === 0 && approvedCLs.length === 0 && (
                  <EmptyState icon={ClipboardDocumentCheckIcon} title="No competency levelings found." />
                )}
              </Fragment>
            ) : activeSection === 'pending' ? (
              filteredPendingCL.length === 0 ? (
                <EmptyState icon={CheckCircleIcon} title={isAMDashboard ? 'No pending CLs for assistant manager approval.' : 'No pending CLs for manager approval.'} />
              ) : (
                <PendingTable data={filteredPendingCL} goTo={goTo} isAMDashboard={isAMDashboard} />
              )
            ) : activeSection === 'returned' ? (
              returnedCLs.length === 0 ? (
                <EmptyState title="No CLs returned to supervisor." />
              ) : (
                <HistoryTable data={returnedCLs} goTo={goTo} isAMDashboard={isAMDashboard} />
              )
            ) : activeSection === 'approved' ? (
              approvedCLs.length === 0 ? (
                <EmptyState title={isAMDashboard ? 'No CLs approved by assistant manager.' : 'No CLs approved by manager.'} />
              ) : (
                <HistoryTable data={approvedCLs} goTo={goTo} isAMDashboard={isAMDashboard} />
              )
            ) : activeSection === 'department' ? (
              <Fragment>
                {/* Status Filter for Department Tracking */}
                <div className="mb-4 max-w-xs">
                  <label htmlFor="mgr-dept-status" className={LABEL}>Filter by status</label>
                  <select
                    id="mgr-dept-status"
                    value={departmentStatusFilter}
                    onChange={(e) => setDepartmentStatusFilter(e.target.value)}
                    className={SELECT}
                  >
                    <option value="ALL">All Status</option>
                    <option value="PENDING_EMPLOYEE">Pending Employee</option>
                    <option value="PENDING_MANAGER">Pending Manager</option>
                    <option value="PENDING_HR">Pending HR</option>
                    <option value="PENDING_AM">Pending AM</option>
                    <option value="APPROVED">Approved</option>
                    <option value="DRAFT">Draft</option>
                  </select>
                </div>

                {filteredDepartmentCLs.length === 0 ? (
                  <EmptyState title="No CLs found for the selected status." />
                ) : (
                  <DepartmentTrackingTable data={filteredDepartmentCLs} goTo={goTo} />
                )}
              </Fragment>
            ) : activeSection === 'employees' ? (
              <EmployeeCompetenciesView
                employees={employees}
                supervisors={supervisors}
                selectedSupervisorId={selectedSupervisorId}
                searchQuery={employeeSearchTerm}
                setSearchQuery={setEmployeeSearchTerm}
                viewMode={viewMode}
                setViewMode={setViewMode}
                hasCompetenciesOnly={hasCompetenciesOnly}
                setHasCompetenciesOnly={setHasCompetenciesOnly}
                goTo={goTo}
              />
            ) : activeSection === 'idp_pending' ? (
              <div className="mb-6">
                <SectionHeader as="h3" className="mb-3" title={`IDPs For Your Approval${selectedSupervisor ? ` (${selectedSupervisor.name})` : ''}`} />
                {filteredPendingIDPs.length === 0 ? (
                  <EmptyState title="No IDPs pending your approval." />
                ) : (
                  <div className={TABLE_WRAP}>
                    <div className="overflow-x-auto">
                      <table className={TABLE}>
                        <thead className={THEAD}>
                          <tr>
                            <Th>IDP ID</Th>
                            <Th>Employee</Th>
                            <Th>Position</Th>
                            <Th>Status</Th>
                            <Th>Created At</Th>
                            <Th className="text-right">Actions</Th>
                          </tr>
                        </thead>
                        <tbody className={TBODY}>
                          {filteredPendingIDPs.map(idp => (
                            <tr key={idp.id} className={TR}>
                              <Td className="font-medium text-gray-800">{idp.id}</Td>
                              <Td>{idp.employee_name}</Td>
                              <Td>{idp.position_id ? `Position #${idp.position_id}` : ''}</Td>
                              <Td><span className={`${statusBadgeClass(idp.status)} whitespace-nowrap`}>{idp.status}</span></Td>
                              <Td className="whitespace-nowrap text-gray-500">{idp.created_at ? new Date(idp.created_at).toLocaleString() : ''}</Td>
                              <Td className="text-right">
                                <button type="button" onClick={() => openIdpView(idp)} className={BTN_ROW}>View</button>
                              </Td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  </div>
                )}
              </div>
            ) : activeSection === 'idp_all' ? (
              <Fragment>
                {filteredIDPsByStatus.pending_am && filteredIDPsByStatus.pending_am.length > 0 && (
                  <div className="mb-8">
                    <SectionHeader as="h3" className="mb-3" title="For Approval by Assistant Manager" />
                    <IDPTable data={filteredIDPsByStatus.pending_am} openIdpView={openIdpView} />
                  </div>
                )}
                {filteredIDPsByStatus.pending_manager.length > 0 && (
                  <div className="mb-8">
                    <SectionHeader as="h3" className="mb-3" title="For Approval by Manager" />
                    <IDPTable data={filteredIDPsByStatus.pending_manager} openIdpView={openIdpView} />
                  </div>
                )}
                {filteredIDPsByStatus.pending_hr.length > 0 && (
                  <div className="mb-8">
                    <SectionHeader as="h3" className="mb-3" title="For Approval by HR" />
                    <IDPTable data={filteredIDPsByStatus.pending_hr} openIdpView={openIdpView} />
                  </div>
                )}
                {filteredIDPsByStatus.for_completion.length > 0 && (
                  <div className="mb-8">
                    <SectionHeader as="h3" className="mb-3" title="For Completion" />
                    <IDPTable data={filteredIDPsByStatus.for_completion} openIdpView={openIdpView} />
                  </div>
                )}
                {filteredIDPsByStatus.approved.length > 0 && (
                  <div className="mb-8">
                    <SectionHeader as="h3" className="mb-3" title="Approved" />
                    <IDPTable data={filteredIDPsByStatus.approved} openIdpView={openIdpView} />
                  </div>
                )}
                {idpSectionCounts.all === 0 && (
                  <EmptyState icon={BookOpenIcon} title="No IDPs found." />
                )}
              </Fragment>
            ) : activeSection === 'idp_pending_am' ? (
              filteredIDPsByStatus.pending_am.length === 0 ? (
                <EmptyState title="No IDPs pending assistant manager approval." />
              ) : (
                <IDPTable data={filteredIDPsByStatus.pending_am} openIdpView={openIdpView} />
              )
            ) : activeSection === 'idp_pending_manager' ? (
              filteredIDPsByStatus.pending_manager.length === 0 ? (
                <EmptyState title="No IDPs pending manager approval." />
              ) : (
                <IDPTable data={filteredIDPsByStatus.pending_manager} openIdpView={openIdpView} />
              )
            ) : activeSection === 'idp_pending_hr' ? (
              filteredIDPsByStatus.pending_hr.length === 0 ? (
                <EmptyState title="No IDPs pending HR approval." />
              ) : (
                <IDPTable data={filteredIDPsByStatus.pending_hr} openIdpView={openIdpView} />
              )
            ) : activeSection === 'idp_for_completion' ? (
              filteredIDPsByStatus.for_completion.length === 0 ? (
                <EmptyState title="No IDPs for completion." />
              ) : (
                <IDPTable data={filteredIDPsByStatus.for_completion} openIdpView={openIdpView} />
              )
            ) : activeSection === 'idp_approved' ? (
              filteredIDPsByStatus.approved.length === 0 ? (
                <EmptyState title={isAMDashboard ? 'No assistant manager-approved IDPs.' : 'No manager-approved IDPs.'} />
              ) : (
                <IDPTable data={filteredIDPsByStatus.approved} openIdpView={openIdpView} />
              )
            ) : activeSection === 'idp_cycle_completed' ? (
              filteredIDPsByStatus.cycle_completed.length === 0 ? (
                <EmptyState title="No cycle-completed IDPs." />
              ) : (
                <IDPTable data={filteredIDPsByStatus.cycle_completed} openIdpView={openIdpView} />
              )
            ) : null}
          </section>
        </div>
      </main>

      {/* Profile Modal */}
      <ProfileModal open={profileModalOpen} user={user} onClose={() => setProfileModalOpen(false)} />

      {/* RIGHT SIDEBAR - Notifications & Recent Actions */}
      <aside className={RIGHT_PANEL}>
        {/* TOP: NOTIFICATIONS */}
        <div className="flex min-h-0 flex-col" style={{ height: '50%' }}>
          <div className="border-b border-gray-200 px-4 pb-3 pt-4">
            <PanelHeader
              icon={BellIcon}
              title="Notifications"
              count={unreadCount}
              highlight
              onExpand={() => setShowFullNotifications(true)}
            />
            <div className="flex items-center justify-between gap-2">
              <FilterTabs value={notificationFilter} onChange={setNotificationFilter} />
              {unreadCount > 0 && (
                <button onClick={handleMarkAllAsRead} className={BTN_LINK}>Mark all read</button>
              )}
            </div>
          </div>

          <div className="no-scrollbar flex-1 space-y-0.5 overflow-y-auto p-2">
            {notifications.length === 0 ? (
              <p className="px-2 py-6 text-center text-sm text-gray-500">No notifications.</p>
            ) : (
              notifications.map((n) => {
                const isUnread = String(n.status || '').toLowerCase() === 'unread';
                return (
                  <button
                    key={n.id}
                    type="button"
                    onClick={() => handleNotificationClick(n)}
                    className={notificationItemClass(isUnread)}
                  >
                    <div className="flex items-start gap-2">
                      <span
                        className={`mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full ${isUnread ? 'bg-blue-600' : 'bg-transparent'}`}
                        aria-label={isUnread ? 'Unread' : undefined}
                      />
                      <p className={`flex-1 whitespace-pre-wrap ${isUnread ? 'font-medium' : ''}`}>
                        {n.message || n.title || 'Notification'}
                      </p>
                      <ModuleTag module={n.module} />
                    </div>
                    {n.created_at && (
                      <p className="mt-1 pl-3.5 text-[11px] text-gray-500">
                        {new Date(n.created_at).toLocaleString()}
                      </p>
                    )}
                  </button>
                );
              })
            )}
          </div>
        </div>

        {/* Divider */}
        <div className="border-t border-gray-200" />

        {/* BOTTOM: RECENT ACTIONS */}
        <div className="flex min-h-0 flex-col" style={{ height: '50%' }}>
          <div className="border-b border-gray-200 px-4 pb-3 pt-4">
            <PanelHeader
              icon={ClockIcon}
              title="Recent Actions"
              count={recentActions.length}
              onExpand={() => setShowFullRecentActions(true)}
            />
            <FilterTabs value={recentFilter} onChange={setRecentFilter} />
          </div>

          <div className="no-scrollbar flex-1 overflow-y-auto p-3">
            {recentActions.length === 0 ? (
              <p className="px-1 py-6 text-center text-sm text-gray-500">No recent actions.</p>
            ) : (
              <table className="w-full table-fixed text-xs">
                <thead className="sticky top-0 bg-white">
                  <tr className="border-b border-gray-200">
                    <th className="px-2 py-1.5 text-left text-[11px] font-semibold uppercase tracking-wide text-gray-500">Action</th>
                    <th className="w-20 px-2 py-1.5 text-right text-[11px] font-semibold uppercase tracking-wide text-gray-500">Date</th>
                  </tr>
                </thead>
                <tbody>
                  {recentActions.slice(0, 10).map((a, idx) => (
                    <tr key={`${a.id}-${idx}`} className="border-t border-gray-100 first:border-t-0">
                      <td className="px-2 py-2">
                        <div className="flex items-center gap-1.5">
                          <p className="truncate font-medium text-gray-800">{a.title || 'Action'}</p>
                          <ModuleTag module={a.module} />
                        </div>
                        {a.description && (
                          <p className="truncate text-[11px] text-gray-500">{a.description}</p>
                        )}
                      </td>
                      <td className="whitespace-nowrap px-2 py-2 text-right align-top text-gray-500">
                        {a.created_at ? new Date(a.created_at).toLocaleDateString() : '-'}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </div>
      </aside>

      <NotificationModal
        open={notificationModalState.open}
        notification={notificationModalState.notification}
        onProceed={() => proceedToNotificationLink(notificationModalState.notification)}
        onClose={closeNotificationModal}
      />

      <FullRecentActionsModal
        open={showFullRecentActions}
        recentActions={recentActions}
        onActionClick={handleRecentActionClick}
        onClose={() => setShowFullRecentActions(false)}
      />

      <FullNotificationsModal
        open={showFullNotifications}
        notifications={notifications}
        onNotificationClick={handleNotificationClick}
        onMarkAllRead={handleMarkAllAsRead}
        onClose={() => setShowFullNotifications(false)}
      />

      {/* Export Modal */}
      <Dialog
        open={exportModal.open}
        title="Export Data"
        onDismiss={closeExportModal}
        size="md"
        bodyClassName="space-y-4 px-5 py-4"
        footer={
          <>
            <button type="button" onClick={closeExportModal} className={BTN_SECONDARY} disabled={exportModal.loading}>Cancel</button>
            <button
              type="button"
              onClick={handleExportCSV}
              className={BTN_PRIMARY}
              disabled={exportModal.loading || !exportModal.startDate || !exportModal.endDate}
              title={!exportModal.startDate || !exportModal.endDate ? 'Please select both start and end dates' : ''}
            >
              {exportModal.loading && <Spinner />}
              {exportModal.loading ? 'Exporting…' : 'Export CSV'}
            </button>
          </>
        }
      >
        <div>
          <label htmlFor="mgr-export-module" className={LABEL}>Module</label>
          <select
            id="mgr-export-module"
            value={exportModal.module}
            onChange={(e) => setExportModal(prev => ({ ...prev, module: e.target.value, selectedStatus: 'ALL' }))}
            className={SELECT}
          >
            <option value="CL">Competency Leveling (CL)</option>
            <option value="IDP">Individual Development Plan (IDP)</option>
          </select>
        </div>

        <div>
          <label htmlFor="mgr-export-employee" className={LABEL}>
            Employee <span className="ml-1 font-normal text-gray-500">(Filter by specific employee or all)</span>
          </label>
          <select
            id="mgr-export-employee"
            value={exportModal.employee || selectedEmployee}
            onChange={(e) => setExportModal(prev => ({ ...prev, employee: e.target.value }))}
            className={SELECT}
          >
            <option value="ALL">All Employees</option>
            {employees.map(emp => (
              <option key={emp.id} value={emp.employee_id || emp.employee_code || emp.id}>{emp.name} ({emp.employee_id || emp.employee_code})</option>
            ))}
          </select>
        </div>

        <div className="grid grid-cols-2 gap-4">
          <div>
            <label htmlFor="mgr-export-start" className={LABEL}>Start date</label>
            <input id="mgr-export-start" type="date" value={exportModal.startDate} onChange={(e) => setExportModal(prev => ({ ...prev, startDate: e.target.value }))} className={INPUT} max={exportModal.endDate || new Date().toISOString().split('T')[0]} />
          </div>
          <div>
            <label htmlFor="mgr-export-end" className={LABEL}>End date</label>
            <input id="mgr-export-end" type="date" value={exportModal.endDate} onChange={(e) => setExportModal(prev => ({ ...prev, endDate: e.target.value }))} className={INPUT} min={exportModal.startDate} max={new Date().toISOString().split('T')[0]} />
          </div>
        </div>

        <div>
          <label htmlFor="mgr-export-status" className={LABEL}>Status filter</label>
          <select id="mgr-export-status" value={exportModal.selectedStatus} onChange={(e) => setExportModal(prev => ({ ...prev, selectedStatus: e.target.value }))} className={SELECT}>
            <option value="ALL">All Statuses</option>
            {exportModal.module === 'CL' ? (
              CL_STATUS_SECTIONS.map(section => (
                <option key={section.key} value={section.key}>{section.label}</option>
              ))
            ) : (
              [
                'DRAFT','RETURNED','PENDING_EMPLOYEE','PENDING_HR','PENDING_AM','FOR_COMPLETION','PENDING_MANAGER','CYCLE_COMPLETED'
              ].map(s => <option key={s} value={s}>{s.replaceAll('_',' ')}</option>)
            )}
          </select>
        </div>
      </Dialog>
    </div>
  );
}

/* ----------------- Reusable Components ----------------- */

function PendingTable({ data, goTo, isAMDashboard }) {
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
              <Th>{isAMDashboard ? 'For AM Approval' : 'Status'}</Th>
              <Th>Submitted At</Th>
              <Th className="text-right">Actions</Th>
            </tr>
          </thead>

          <tbody className={TBODY}>
            {data.map((item) => (
              <tr key={item.id} className={TR}>
                <Td className="font-medium text-gray-800">{item.id}</Td>
                <Td className="font-medium text-gray-800">{item.employee_name}</Td>
                <Td>{item.employee_code || item.employee_id}</Td>
                <Td>{item.department_name}</Td>
                <Td>{item.position_title}</Td>
                <Td>
                  <span className={`${statusBadgeClass(item.status)} whitespace-nowrap`}>
                    {isAMDashboard ? 'For AM Approval' : displayStatus(item.status)}
                  </span>
                </Td>
                <Td className="whitespace-nowrap text-gray-500">{new Date(item.submitted_at).toLocaleString()}</Td>

                <Td className="text-right">
                  <button
                    type="button"
                    onClick={() => goTo(`/futura/cl/submissions/${item.id}`)}
                    className={`${BTN_ROW} whitespace-nowrap`}
                  >
                    Review & Decide
                  </button>
                </Td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

// History table – MANAGER ACTIVITY LOG (APPROVED / RETURNED)
function HistoryTable({ data, goTo, isAMDashboard }) {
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
              <Th>{isAMDashboard ? 'AM Decision' : 'Manager Decision'}</Th>
              <Th>{isAMDashboard ? 'AM Decided At' : 'Manager Decided At'}</Th>
              <Th className="text-right">Actions</Th>
            </tr>
          </thead>

          <tbody className={TBODY}>
            {data.map((item) => {
              const decision = isAMDashboard ? (item.am_decision || '-') : (item.manager_decision || '-');
              return (
                <tr key={item.id} className={TR}>
                  <Td className="font-medium text-gray-800">{item.id}</Td>
                  <Td className="font-medium text-gray-800">{item.employee_name}</Td>
                  <Td>{item.employee_code || item.employee_id}</Td>
                  <Td>{item.department_name}</Td>
                  <Td>{item.position_title}</Td>
                  <Td>
                    {decision === '-' ? decision : <span className={statusBadgeClass(decision)}>{decision}</span>}
                  </Td>
                  <Td className="whitespace-nowrap text-gray-500">
                    {isAMDashboard
                      ? (item.am_decided_at ? new Date(item.am_decided_at).toLocaleString() : '-')
                      : (item.manager_decided_at ? new Date(item.manager_decided_at).toLocaleString() : '-')}
                  </Td>
                  <Td className="text-right">
                    <button
                      type="button"
                      onClick={() => goTo(`/futura/cl/submissions/${item.id}?viewOnly=true`)}
                      className={`${BTN_ROW} whitespace-nowrap`}
                    >
                      View Details
                    </button>
                  </Td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}

// Department Tracking table - ALL CLs in manager's department
function DepartmentTrackingTable({ data, goTo }) {
  return (
    <div className={TABLE_WRAP}>
      <div className="overflow-x-auto">
        <table className={TABLE}>
          <thead className={THEAD}>
            <tr>
              <Th>ID</Th>
              <Th>Employee</Th>
              <Th>Supervisor</Th>
              <Th>Position</Th>
              <Th>Status</Th>
              <Th>Updated</Th>
              <Th className="text-right">Action</Th>
            </tr>
          </thead>

          <tbody className={TBODY}>
            {data.map((item) => (
              <tr key={item.id} className={TR}>
                <Td className="font-medium text-gray-800">{item.id}</Td>
                <Td>
                  <div className="font-medium text-gray-800">{item.employee_name}</div>
                  <div className="text-xs text-gray-500">{item.employee_code || item.employee_id}</div>
                </Td>
                <Td>{item.supervisor_name || '-'}</Td>
                <Td>{item.position_title}</Td>
                <Td>
                  <span className={`${statusBadgeClass(item.status)} whitespace-nowrap`}>
                    {displayStatus(item.status)}
                  </span>
                </Td>
                <Td className="whitespace-nowrap text-gray-500">
                  {item.updated_at
                    ? new Date(item.updated_at).toLocaleDateString()
                    : '-'}
                </Td>
                <Td className="text-right">
                  <button
                    type="button"
                    onClick={() => goTo(`/futura/cl/submissions/${item.id}?viewOnly=true`)}
                    className={BTN_ROW}
                  >
                    View
                  </button>
                </Td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

function NotificationModal({ open, notification, onProceed, onClose }) {
  const [canProceed, setCanProceed] = useState(true);

  useEffect(() => {
    if (!open || !notification) return;

    async function checkIfActionNeeded() {
      try {
        const url = notification.url || '';
        const msg = String(notification.message || '').toLowerCase();
        // If the message indicates acknowledgement or informational, don't show action
        if (msg.includes('acknowledg') || msg.includes('acknowledged') || msg.includes('requires completion per hr')) {
          setCanProceed(false);
          return;
        }

        // Manager review links: check current status via manager APIs
        if (url.includes('/futura/cl/manager/')) {
          const clean = String(url).split('?')[0].split('#')[0];
          const parts = clean.split('/').filter(Boolean);
          const id = parts[parts.length - 1];
          if (!id) { setCanProceed(true); return; }
          const data = await apiRequest(`/api/cl/manager/${id}`);
          const status = (data && data.status) ? String(data.status).toUpperCase() : '';
          // Manager action required when status is PENDING_MANAGER or RETURNED
          setCanProceed(['PENDING_MANAGER', 'RETURNED'].includes(status));
        } else if (url.includes('/idp/manager/') || url.includes('/idp/am/')) {
          const clean = String(url).split('?')[0].split('#')[0];
          const parts = clean.split('/').filter(Boolean);
          const id = parts[parts.length - 1];
          if (!id) { setCanProceed(true); return; }
          const res = await apiRequest(`/api/idp/manager/${id}`);
          // idp may return header.status
          const status = (res && res.header && res.header.status) ? String(res.header.status).toUpperCase() : '';
          setCanProceed(['PENDING_MANAGER', 'PENDING_AM', 'RETURNED'].includes(status));
        } else {
          // Non-review links keep the button visible
          setCanProceed(true);
        }
      } catch (err) {
        console.debug('[NotificationModal] status check failed', err);
        setCanProceed(false);
      }
    }

    checkIfActionNeeded();
  }, [open, notification]);

  if (!open || !notification) return null;

  const isUnread = String(notification.status || '').toLowerCase() === 'unread';

  return (
    <Dialog
      open
      title="Notification Details"
      onDismiss={onClose}
      footer={
        <>
          <button type="button" onClick={onClose} className={BTN_SECONDARY}>Close</button>
          {canProceed && (
            <button type="button" onClick={() => onProceed && onProceed(notification)} className={BTN_PRIMARY}>
              Go to Form
            </button>
          )}
        </>
      }
    >
      <dl className="space-y-4 text-sm">
        <div>
          <dt className={LABEL}>Message</dt>
          <dd className="text-gray-800">{notification.message || notification.title || 'No message'}</dd>
        </div>
        {notification.module && (
          <div>
            <dt className={LABEL}>Module</dt>
            <dd className="text-gray-800">{notification.module}</dd>
          </div>
        )}
        {notification.created_at && (
          <div>
            <dt className={LABEL}>Time</dt>
            <dd className="text-gray-800">{new Date(notification.created_at).toLocaleString()}</dd>
          </div>
        )}
        <div>
          <dt className={LABEL}>Status</dt>
          <dd><span className={isUnread ? BADGE_TONES.info : BADGE}>{notification.status || 'Unknown'}</span></dd>
        </div>
      </dl>
    </Dialog>
  );
}

function FullRecentActionsModal({ open, recentActions, onClose }) {
  const [dateFilter, setDateFilter] = useState({ startDate: '', endDate: '' });
  const [searchTerm, setSearchTerm] = useState('');
  const [currentPage, setCurrentPage] = useState(1);
  const PAGE_SIZE = 10;


  // Reset pagination when filters change
  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setCurrentPage(1);
  }, [dateFilter, searchTerm]);

  // Filter actions by date range and search term
  const filteredActions = recentActions.filter(a => {
    // Date filtering
    if (a.created_at) {
      const actionDate = new Date(a.created_at);
      const start = dateFilter.startDate ? new Date(dateFilter.startDate) : null;
      const end = dateFilter.endDate ? new Date(dateFilter.endDate) : null;
      
      if (start && actionDate < start) return false;
      if (end) {
        const endOfDay = new Date(end);
        endOfDay.setHours(23, 59, 59, 999);
        if (actionDate > endOfDay) return false;
      }
    }
    
    // Search term filtering (by employee name)
    if (searchTerm.trim()) {
      const search = searchTerm.toLowerCase();
      const employeeName = (a.employee_name || a.employee || '').toLowerCase();
      if (!employeeName.includes(search)) return false;
    }
    
    return true;
  });

  const totalPages = Math.ceil(filteredActions.length / PAGE_SIZE) || 1;
  const startIdx = (currentPage - 1) * PAGE_SIZE;
  const paginatedActions = filteredActions.slice(startIdx, startIdx + PAGE_SIZE);

  if (!open) return null;

  return (
    <Dialog open title="Recent Actions" onDismiss={onClose} size="xl" bodyClassName="p-0">
      <div className="grid grid-cols-1 gap-3 border-b border-gray-200 px-5 py-4 sm:grid-cols-[1fr_1fr_auto] sm:items-end">
        <div>
          <label htmlFor="mgr-ra-start" className={LABEL}>Start date</label>
          <input
            id="mgr-ra-start"
            type="date"
            value={dateFilter.startDate}
            onChange={(e) => setDateFilter({ ...dateFilter, startDate: e.target.value })}
            className={INPUT}
          />
        </div>
        <div>
          <label htmlFor="mgr-ra-end" className={LABEL}>End date</label>
          <input
            id="mgr-ra-end"
            type="date"
            value={dateFilter.endDate}
            onChange={(e) => setDateFilter({ ...dateFilter, endDate: e.target.value })}
            className={INPUT}
          />
        </div>
        <button
          type="button"
          onClick={() => {
            setDateFilter({ startDate: '', endDate: '' });
            setSearchTerm('');
          }}
          className={BTN_SECONDARY}
        >
          Clear
        </button>

        {/* Search by Employee Name */}
        <div className="sm:col-span-3">
          <label htmlFor="mgr-ra-search" className={LABEL}>Search employee name</label>
          <input
            id="mgr-ra-search"
            type="text"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            placeholder="Search by employee name..."
            className={INPUT}
          />
        </div>
      </div>

      <div className="px-5 py-4">
        {filteredActions.length === 0 ? (
          <p className="py-8 text-center text-sm text-gray-500">No recent actions found.</p>
        ) : (
          <div className={TABLE_WRAP}>
            <div className="overflow-x-auto">
              <table className={TABLE}>
                <thead className={THEAD}>
                  <tr>
                    <Th>Action</Th>
                    <Th>Description</Th>
                    <Th>Date</Th>
                  </tr>
                </thead>
                <tbody className={TBODY}>
                  {paginatedActions.map((a, idx) => (
                    <tr key={`${a.id}-${idx}`} className={TR}>
                      <Td className="font-medium text-gray-800">{a.title || 'Action'}</Td>
                      <Td>{a.description || '-'}</Td>
                      <Td className="whitespace-nowrap text-gray-500">
                        {a.created_at ? new Date(a.created_at).toLocaleString() : '-'}
                      </Td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <div className="flex flex-wrap items-center justify-between gap-3 border-t border-gray-200 px-4 py-3">
              <p className="text-xs text-gray-500">
                Showing {(startIdx + 1)}–{Math.min(startIdx + PAGE_SIZE, filteredActions.length)} of {filteredActions.length}
              </p>
              <div className="flex flex-wrap items-center gap-1">
                <button
                  className={BTN_ROW}
                  onClick={() => setCurrentPage(p => Math.max(1, p - 1))}
                  disabled={currentPage === 1}
                >
                  Prev
                </button>
                {Array.from({ length: totalPages }).map((_, i) => (
                  <button
                    key={i}
                    className={`inline-flex h-8 min-w-8 items-center justify-center rounded-md border px-2 text-xs font-medium tabular-nums transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-600 ${
                      currentPage === i + 1
                        ? 'border-blue-600 bg-blue-50 text-blue-600'
                        : 'border-gray-200 bg-white text-gray-800 hover:bg-gray-50'
                    }`}
                    aria-current={currentPage === i + 1 ? 'page' : undefined}
                    onClick={() => setCurrentPage(i + 1)}
                  >
                    {i + 1}
                  </button>
                ))}
                <button
                  className={BTN_ROW}
                  onClick={() => setCurrentPage(p => Math.min(totalPages, p + 1))}
                  disabled={currentPage === totalPages}
                >
                  Next
                </button>
              </div>
            </div>
          </div>
        )}
      </div>
    </Dialog>
  );
}

function FullNotificationsModal({ open, notifications, onNotificationClick, onClose, onMarkAllRead }) {
  if (!open) return null;

  const unreadCount = notifications.filter(n => String(n.status || '').toLowerCase() === 'unread').length;

  return (
    <Dialog
      open
      title="All Notifications"
      onDismiss={onClose}
      size="xl"
      bodyClassName="p-2"
      headerExtra={
        unreadCount > 0 && (
          <button
            onClick={() => {
              onMarkAllRead();
            }}
            className={BTN_LINK}
          >
            Mark all as read ({unreadCount})
          </button>
        )
      }
    >
      {notifications.length === 0 ? (
        <p className="py-8 text-center text-sm text-gray-500">No notifications found.</p>
      ) : (
        <div className="space-y-0.5">
          {notifications.map((n, idx) => {
            const isUnread = String(n.status || '').toLowerCase() === 'unread';
            return (
              <button
                key={`${n.id}-${idx}`}
                type="button"
                onClick={() => {
                  onNotificationClick(n);
                  onClose();
                }}
                className={`${notificationItemClass(isUnread)} px-4 py-3`}
              >
                <div className="flex items-start gap-3">
                  <span
                    className={`mt-1.5 h-2 w-2 shrink-0 rounded-full ${isUnread ? 'bg-blue-600' : 'bg-transparent'}`}
                    aria-hidden="true"
                  />
                  <div className="min-w-0 flex-1">
                    <p className={isUnread ? 'font-medium' : ''}>{n.message || n.title || 'Notification'}</p>
                    <p className="mt-1 flex flex-wrap items-center gap-2 text-xs text-gray-500">
                      {n.module && <span>Module: <ModuleTag module={n.module} /></span>}
                      {n.created_at && <span>{new Date(n.created_at).toLocaleString()}</span>}
                    </p>
                  </div>
                  {isUnread && (
                    <span className={`${BADGE_TONES.info} shrink-0`}>Unread</span>
                  )}
                </div>
              </button>
            );
          })}
        </div>
      )}
    </Dialog>
  );
}

// Employee Competencies View Component
function EmployeeCompetenciesView({ employees, supervisors, selectedSupervisorId, searchQuery, viewMode, setViewMode, hasCompetenciesOnly, setHasCompetenciesOnly, goTo }) {
  // Filter employees by selected supervisor. If no supervisor selected, show all provided employees.
  const employeesForSupervisor = useMemo(() => {
    if (!selectedSupervisorId) return employees || [];
    return (employees || []).filter(emp => String(emp.supervisor_id) === String(selectedSupervisorId));
  }, [employees, selectedSupervisorId]);

  // Find the selected supervisor's name    
  const selectedSupervisor = useMemo(() => {
    return supervisors.find(s => s.id === selectedSupervisorId);
  }, [supervisors, selectedSupervisorId]);

  const filteredEmployees = useMemo(() => {
    let list = employeesForSupervisor;
    if (hasCompetenciesOnly) {
      list = list.filter(emp => (emp.competencyCount || 0) > 0);
    }
    if (!searchQuery.trim()) return list;
    const query = searchQuery.toLowerCase();
    return list.filter(emp => 
      emp.name?.toLowerCase().includes(query) ||
      emp.employee_id?.toLowerCase().includes(query) ||
      emp.position_title?.toLowerCase().includes(query)
    );
  }, [employeesForSupervisor, hasCompetenciesOnly, searchQuery]);

  const toggleClass = (active) =>
    `flex h-9 w-9 items-center justify-center rounded-md transition-colors duration-150 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-600 ${
      active ? 'bg-blue-50 text-blue-600' : 'text-gray-500 hover:bg-gray-100 hover:text-gray-800'
    }`;

  return (
    <div>
      {/* Header with View Toggle */}
      <SectionHeader
        as="h3"
        title={selectedSupervisor ? `Employees under ${selectedSupervisor.name}` : 'My Employees'}
        description={selectedSupervisor ? `Supervisor ID: ${selectedSupervisor.employee_id}` : undefined}
        aside={
          <div className="flex items-center gap-1 rounded-md border border-gray-200 bg-white p-0.5" role="group" aria-label="View mode">
            <button
              type="button"
              onClick={() => setViewMode('grid')}
              className={toggleClass(viewMode === 'grid')}
              title="Grid View"
              aria-label="Grid view"
              aria-pressed={viewMode === 'grid'}
            >
              <Squares2X2Icon className="h-5 w-5" aria-hidden="true" />
            </button>
            <button
              type="button"
              onClick={() => setViewMode('list')}
              className={toggleClass(viewMode === 'list')}
              title="List View"
              aria-label="List view"
              aria-pressed={viewMode === 'list'}
            >
              <ListBulletIcon className="h-5 w-5" aria-hidden="true" />
            </button>
          </div>
        }
      />

      {/* Filters: show-only checkbox (search is handled by header input) */}
      <div className="mb-4 flex items-center justify-between">
        <label htmlFor="mgr-has-competencies" className="inline-flex items-center gap-2 text-sm text-gray-600">
          <input
            id="mgr-has-competencies"
            type="checkbox"
            checked={hasCompetenciesOnly}
            onChange={(e) => setHasCompetenciesOnly(e.target.checked)}
            className="h-4 w-4 rounded border-gray-300 accent-blue-600"
          />
          Show only employees with competencies
        </label>
      </div>

      {filteredEmployees.length === 0 ? (
        <EmptyState
          icon={UsersIcon}
          title={searchQuery ? 'No employees found matching your search.' : 'No employees found.'}
        />
      ) : viewMode === 'grid' ? (
        <div className="grid grid-cols-1 gap-4 @lg:grid-cols-2 @3xl:grid-cols-3">
          {filteredEmployees.map((emp) => (
            <EmployeeCard key={emp.id} employee={emp} goTo={goTo} />
          ))}
        </div>
      ) : (
        <div className="space-y-2">
          {filteredEmployees.map((emp) => (
            <EmployeeListItem key={emp.id} employee={emp} goTo={goTo} />
          ))}
        </div>
      )}
    </div>
  );
}

const EMPLOYEE_TILE =
  'flex gap-3 rounded-lg border border-gray-200 bg-white text-left transition-colors duration-150 hover:border-gray-300 hover:bg-gray-50 ' +
  'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-600';

function EmployeeAvatar() {
  return (
    <div className="flex h-10 w-10 items-center justify-center rounded-full bg-gray-100 text-gray-400">
      <UserIcon className="h-5 w-5" aria-hidden="true" />
    </div>
  );
}

// Employee Card Component (Grid View)
function EmployeeCard({ employee, goTo }) {
  const latestDate = employee.latestCL?.created_at
    ? new Date(employee.latestCL.created_at).toLocaleDateString()
    : null;

  return (
    <button
      type="button"
      onClick={() => employee.latestCL && goTo(`/futura/cl/submissions/${employee.latestCL.id}?viewOnly=true`)}
      className={`${EMPLOYEE_TILE} items-start p-4`}
    >
      {/* Avatar / Icon */}
      <div className="mt-0.5 shrink-0">
        <EmployeeAvatar />
      </div>

      {/* Text content */}
      <div className="min-w-0 flex-1">
        <div className="flex items-center justify-between gap-2">
          <div className="truncate text-sm font-semibold text-gray-800">
            {employee.name}
          </div>
          <span className={`${BADGE} shrink-0`}>
            {employee.employee_id}
          </span>
        </div>

        {employee.position_title && (
          <div className="mt-1 text-xs text-gray-500">
            {employee.position_title}
          </div>
        )}

        <div className="mt-3 flex flex-wrap items-center gap-1.5">
          <span className={BADGE}>
            {employee.competencyCount || 0} competenc{employee.competencyCount === 1 ? 'y' : 'ies'}
          </span>

          <span className={BADGE}>
            {employee.historyCount || 0} CL record(s)
          </span>

          {employee.latestCL?.status ? (
            <span className={statusBadgeClass(employee.latestCL.status)}>
              Latest: {displayStatus(employee.latestCL.status)}
              {latestDate ? ` • ${latestDate}` : ''}
            </span>
          ) : (
            <span className={BADGE}>
              No CL yet
            </span>
          )}
        </div>

        <div className="mt-2 text-[11px] text-gray-500">
          {employee.latestCL ? 'Click to view latest CL' : 'No CL available'}
        </div>
      </div>
    </button>
  );
}

// Employee List Item Component (List View)
function EmployeeListItem({ employee, goTo }) {
  return (
    <button
      type="button"
      onClick={() => employee.latestCL && goTo(`/futura/cl/submissions/${employee.latestCL.id}?viewOnly=true`)}
      className={`${EMPLOYEE_TILE} w-full items-center px-4 py-3`}
    >
      {/* Avatar / Icon */}
      <div className="shrink-0">
        <EmployeeAvatar />
      </div>

      {/* Main Content - Horizontal Layout */}
      <div className="flex flex-1 flex-wrap items-center justify-between gap-x-4 gap-y-2">
        <div className="flex min-w-0 flex-1 items-center gap-4">
          <div className="min-w-0 flex-1">
            <div className="flex items-center gap-2">
              <div className="truncate text-sm font-semibold text-gray-800">
                {employee.name}
              </div>
              <span className={`${BADGE} shrink-0`}>
                {employee.employee_id}
              </span>
            </div>

            {employee.position_title && (
              <div className="mt-0.5 truncate text-xs text-gray-500">
                {employee.position_title}
              </div>
            )}
          </div>
        </div>

        <div className="flex shrink-0 flex-wrap items-center gap-1.5">
          <span className={`${BADGE} whitespace-nowrap`}>
            {employee.competencyCount || 0} competenc{employee.competencyCount === 1 ? 'y' : 'ies'}
          </span>

          <span className={`${BADGE} whitespace-nowrap`}>
            {employee.historyCount || 0} CL
          </span>

          {employee.latestCL?.status ? (
            <span className={`${statusBadgeClass(employee.latestCL.status)} whitespace-nowrap`}>
              {displayStatus(employee.latestCL.status)}
            </span>
          ) : (
            <span className={`${BADGE} whitespace-nowrap`}>
              No CL
            </span>
          )}
        </div>
      </div>
    </button>
  );
}

// IDP Viewing Modal Component
// IDP Full Page View Component (matches supervisor's CreateIDPPage exactly)
function IDPFullPageView({ open, idp, employee, supervisor, loading, items, header, onClose, areaColor, getCompetencyCompletionStatus }) {
  const [showScoringGuide, setShowScoringGuide] = useState(false);
  const [actionLoading, setActionLoading] = useState(false);
  const [remarks, setRemarks] = useState('');

  // Approve IDP handler
  const handleApproveIDP = async () => {
    try {
      setActionLoading(true);
      await apiRequest(`/api/idp/${idp.id}/manager/approve`, {
        method: 'PUT',
        body: JSON.stringify({ remarks }),
      });
      alert('IDP approved successfully');
      onClose(); // Close the view and refresh
    } catch (err) {
      console.error('Error approving IDP:', err);
      alert('Failed to approve IDP: ' + (err.message || 'Unknown error'));
    } finally {
      setActionLoading(false);
    }
  };

  // Return IDP handler
  const handleReturnIDP = async () => {
    if (!remarks.trim()) {
      alert('Please provide remarks before returning the IDP');
      return;
    }
    
    try {
      setActionLoading(true);
      await apiRequest(`/api/idp/${idp.id}/manager/return`, {
        method: 'PUT',
        body: JSON.stringify({ remarks }),
      });
      alert('IDP returned to supervisor');
      onClose(); // Close the view and refresh
    } catch (err) {
      console.error('Error returning IDP:', err);
      alert('Failed to return IDP: ' + (err.message || 'Unknown error'));
    } finally {
      setActionLoading(false);
    }
  };
  
  if (!open) return null;

  const creationDate = header?.created_at ? new Date(header.created_at).toLocaleDateString() : new Date().toLocaleDateString();

  if (loading) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-white px-4">
        <div className={`w-full max-w-sm ${CARD}`}>
          <LoadingState label="Loading IDP details…" />
        </div>
      </div>
    );
  }

  const headerStatus = idp?.status || header?.status;

  return (
    <div className="min-h-screen bg-white text-gray-800">
      {/* Header - plain white bar */}
      <div className="sticky top-0 z-40 border-b border-gray-200 bg-white">
        <div className="mx-auto max-w-7xl px-4 py-4 sm:px-6 lg:px-8">
          <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div className="flex min-w-0 items-start gap-3 sm:items-center">
              <button
                onClick={onClose}
                className="flex h-9 w-9 shrink-0 items-center justify-center rounded-md border border-gray-200 bg-white text-gray-500 transition-colors duration-150 hover:bg-gray-50 hover:text-gray-800 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-600"
                aria-label="Back"
              >
                <ArrowLeftIcon className="h-5 w-5" aria-hidden="true" />
              </button>

              <div className="min-w-0">
                <div className="flex flex-wrap items-center gap-3">
                  <h1 className="text-xl font-semibold leading-tight text-gray-800">Individual Development Plan (IDP)</h1>
                  <span className={statusBadgeClass(headerStatus)}>
                    {headerStatus || 'For Manager Approval'}
                  </span>
                </div>
                <p className="mt-0.5 truncate text-xs text-gray-500">
                  View IDP for {employee?.name || ''}
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Content */}
      <div className="mx-auto max-w-7xl space-y-6 px-4 py-8 sm:px-6 lg:px-8">

        {/* Top summary - Employee Information */}
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
          <div className={`${CARD} p-5 lg:col-span-2`}>
            <div className="mb-4 flex items-start justify-between gap-3">
              <div>
                <h2 className={SECTION_TITLE}>Employee Information</h2>
                <p className="mt-1 text-sm text-gray-500">Review details and development activity information.</p>
              </div>
              <div className="text-right text-xs text-gray-500">
                <div className="hidden sm:block">Date of IDP creation</div>
                <div className="font-semibold text-gray-800">{creationDate}</div>
              </div>
            </div>

            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-5">
              <div className="min-w-0">
                <span className={LABEL}>Name</span>
                <div className={READONLY_FIELD}>{employee?.name}</div>
              </div>
              <div className="min-w-0">
                <span className={LABEL}>Position</span>
                <div className={READONLY_FIELD}>{employee?.position_title}</div>
              </div>
              <div className="min-w-0">
                <span className={LABEL}>Department</span>
                <div className={READONLY_FIELD}>{employee?.department_name}</div>
              </div>
              <div className="min-w-0">
                <span className={LABEL}>Supervisor/Manager</span>
                <div className={READONLY_FIELD}>{supervisor?.name}</div>
              </div>
              <div className="min-w-0">
                <span className={LABEL}>CL Score</span>
                <div className={READONLY_FIELD}>
                  {header?.latest_cl_score ? Number(header.latest_cl_score).toFixed(2) : 'No approved CL'}
                </div>
              </div>
            </div>

            <div className="mt-4 grid grid-cols-1 gap-4 sm:grid-cols-2">
              <div>
                <span className={LABEL}>Review Period</span>
                <div className={READONLY_FIELD}>{header?.review_period || '1st Cycle Performance Review'}</div>
              </div>
              <div>
                <span className={LABEL}>Next Review Date</span>
                <div className={READONLY_FIELD}>
                  {header?.next_review_date ? new Date(header.next_review_date).toLocaleDateString() : 'N/A'}
                </div>
              </div>
            </div>
          </div>

          {/* IDP Status */}
          <div className={`${CARD} p-5`}>
            <h3 className={`mb-3 ${SUBSECTION_TITLE}`}>IDP Status</h3>

            <div className="space-y-3">
              <div>
                <div className={LABEL}>Current Status</div>
                <span className={BADGE}>For Manager Approval</span>
              </div>

              <div>
                <div className={LABEL}>Competencies</div>
                <p className="text-sm font-semibold text-gray-800">{items?.length || 0} development plan{items?.length !== 1 ? 's' : ''}</p>
              </div>
            </div>

            <div className="mt-4">
              <button
                onClick={() => setShowScoringGuide(true)}
                className={`${BTN_SECONDARY} w-full`}
              >
                <InformationCircleIcon className="h-5 w-5" aria-hidden="true" />
                View Scoring Guide
              </button>
            </div>
          </div>
        </div>

        {/* Manager Remarks and Action Buttons - Visible at top */}
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
          <div className={`${CARD} p-5 lg:col-span-2`}>
            <label htmlFor="idp-manager-remarks" className={`mb-3 block ${SUBSECTION_TITLE}`}>Manager Remarks</label>
            <textarea
              id="idp-manager-remarks"
              className={TEXTAREA}
              rows="4"
              value={remarks}
              onChange={(e) => setRemarks(e.target.value)}
              placeholder="Enter your remarks for approval or return to supervisor..."
            />

            {/* Action Buttons - stacked so Approve / For Completion appears above Return */}
            <div className="flex flex-col gap-3 pt-4">
              <button
                onClick={handleApproveIDP}
                className={`${BTN_PRIMARY} w-full`}
                disabled={actionLoading}
              >
                {actionLoading ? 'Processing…' : 'Approve IDP'}
              </button>

              <button
                onClick={handleReturnIDP}
                className={`${BTN_DANGER} w-full`}
                disabled={actionLoading}
              >
                {actionLoading ? 'Processing…' : 'Return to Supervisor'}
              </button>

              <button
                onClick={onClose}
                className={`${BTN_SECONDARY} w-full`}
                disabled={actionLoading}
              >
                Cancel
              </button>
            </div>
          </div>

          <div className={`${CARD} p-5`}>
            <h3 className={`mb-3 ${SUBSECTION_TITLE}`}>Action Guide</h3>
            <div className="space-y-3 text-sm text-gray-700">
              <div>
                <p className="mb-1 font-semibold text-gray-800">Approve</p>
                <p>Accept the IDP as is and move to next step</p>
              </div>
              <div>
                <p className="mb-1 font-semibold text-gray-800">Return</p>
                <p>Send back with remarks for supervisor revision</p>
              </div>
            </div>
          </div>
        </div>

        {/* Scoring Guide Modal */}
        <Dialog
          open={showScoringGuide}
          title="Scoring guide for IDP completion and competency mastery"
          onDismiss={() => setShowScoringGuide(false)}
          size="xl"
        >
          <div className="space-y-3">
            {SCORING_GUIDE.map((guide) => (
              <div key={guide.score} className="rounded-lg border border-gray-200 p-4">
                <div className="mb-2 flex items-center gap-3">
                  <span className="rounded-md border border-gray-200 bg-gray-50 px-3 py-1 text-base font-semibold tabular-nums text-gray-800">
                    {guide.score}
                  </span>
                  <span className="font-semibold text-gray-800">{guide.status}</span>
                </div>
                <p className="text-sm leading-relaxed text-gray-700">{guide.description}</p>
              </div>
            ))}
          </div>
        </Dialog>

        {/* Development Plan Section */}
        <div className={`${CARD} overflow-hidden`}>
          <div className="flex items-center justify-between border-b border-gray-200 px-5 py-4">
            <div>
              <h2 className={SECTION_TITLE}>Development Plan</h2>
              <p className="mt-1 text-sm text-gray-500">Detailed competency development activities and progress.</p>
            </div>
            <div className="text-right text-xs text-gray-500">
              <div>{items?.length || 0} competenc{items?.length !== 1 ? 'ies' : 'y'}</div>
            </div>
          </div>

          {!items || items.length === 0 ? (
            <div className="p-5">
              <EmptyState
                title="No development activities found"
                description="This IDP does not contain any development activities."
              />
            </div>
          ) : (
            <div className="space-y-4 p-5">
              {items.map((item, itemIndex) => {
                const activity = (item.development_activity && typeof item.development_activity === 'object')
                  ? item.development_activity
                  : ((item.developmentActivities || [])[0]);
                const chip = areaColor(item.competency_area || 'Technical');
                const competencyStatus = getCompetencyCompletionStatus(item);

                // Calculate activities count
                const mainActivities = activity ? [activity] : [];
                const extraTables = item.extraTables || [];
                const totalActivities = mainActivities.length + extraTables.length;

                return (
                  <div key={item.id || itemIndex} className="overflow-hidden rounded-lg border border-gray-200 bg-white">
                    <div className="border-b border-gray-200 bg-white px-5 py-4">
                      <div className="flex items-center justify-between">
                        <div>
                          <div className="flex flex-wrap items-center gap-3">
                            <span className="text-base font-semibold text-gray-800">{item.competency_name}</span>
                            <span
                              className={`inline-flex items-center gap-2 rounded-md border px-2 py-0.5 text-xs font-medium ${chip.bg} ${chip.text} ${chip.border}`}
                            >
                              <span className={`h-1.5 w-1.5 rounded-full ${chip.dot}`} />
                              {item.competency_area || 'Technical'}
                            </span>
                          </div>
                          <div className="mt-1 text-sm text-gray-700">
                            Current level <span className="font-semibold text-gray-800">{item.current_level}</span> → Target level{' '}
                            <span className="font-semibold text-gray-800">{item.target_level}</span>
                          </div>
                        </div>

                        <div className="flex items-center gap-3">
                          <span className={BADGE}>
                            {totalActivities} {totalActivities === 1 ? 'Activity' : 'Activities'}
                          </span>

                          {/* Progress Circle */}
                          <div className="relative h-12 w-12">
                            <svg className="h-12 w-12 -rotate-90" viewBox="0 0 36 36" aria-hidden="true">
                              <path
                                d="M18 2.0845
                                  a 15.9155 15.9155 0 0 1 0 31.831
                                  a 15.9155 15.9155 0 0 1 0 -31.831"
                                fill="none"
                                stroke="currentColor"
                                className="text-gray-200"
                                strokeWidth="3"
                              />
                              <path
                                d="M18 2.0845
                                  a 15.9155 15.9155 0 0 1 0 31.831
                                  a 15.9155 15.9155 0 0 1 0 -31.831"
                                fill="none"
                                stroke="currentColor"
                                strokeWidth="3"
                                strokeDasharray={`${competencyStatus.percentage}, 100`}
                                className="text-emerald-500 transition-all duration-500"
                              />
                            </svg>
                            <div className="absolute inset-0 flex items-center justify-center">
                              <span className="text-xs font-semibold tabular-nums text-gray-700">{competencyStatus.percentage}%</span>
                            </div>
                          </div>
                        </div>
                      </div>
                    </div>

                    {/* Activity Details */}
                    {activity && (
                      <div className="space-y-4 p-4">
                        <div className="grid grid-cols-1 gap-4 md:grid-cols-2 lg:grid-cols-3">
                          <div>
                            <span className={LABEL}>Activity Type</span>
                            <div className={READONLY_FIELD}>{activity.type || 'N/A'}</div>
                          </div>
                          <div>
                            <span className={LABEL}>Completion Status</span>
                            <div className={READONLY_FIELD}>{activity.completionStatus || activity.status || 'N/A'}</div>
                          </div>
                          <div>
                            <span className={LABEL}>Score</span>
                            <div className={READONLY_FIELD}>{activity.score || 'N/A'}</div>
                          </div>
                          {activity.targetDate && (
                            <div>
                              <span className={LABEL}>Target Date</span>
                              <div className={READONLY_FIELD}>{new Date(activity.targetDate).toLocaleDateString()}</div>
                            </div>
                          )}
                          {activity.actualDate && (
                            <div>
                              <span className={LABEL}>Actual Date</span>
                              <div className={READONLY_FIELD}>{new Date(activity.actualDate).toLocaleDateString()}</div>
                            </div>
                          )}
                        </div>

                        {activity.activity && (
                          <div>
                            <span className={LABEL}>Development Activity</span>
                            <div className={`${READONLY_FIELD} min-h-[60px]`}>{activity.activity}</div>
                          </div>
                        )}

                        {(activity.expectedResults || activity.sharingMethod || activity.applicationMethod) && (
                          <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
                            {activity.expectedResults && (
                              <div>
                                <span className={LABEL}>Expected Results</span>
                                <div className={`${READONLY_FIELD} min-h-[80px]`}>{activity.expectedResults}</div>
                              </div>
                            )}
                            {activity.sharingMethod && (
                              <div>
                                <span className={LABEL}>Knowledge Sharing Method</span>
                                <div className={`${READONLY_FIELD} min-h-[80px]`}>{activity.sharingMethod}</div>
                              </div>
                            )}
                            {activity.applicationMethod && (
                              <div>
                                <span className={LABEL}>Application Method</span>
                                <div className={`${READONLY_FIELD} min-h-[80px]`}>{activity.applicationMethod}</div>
                              </div>
                            )}
                          </div>
                        )}
                      </div>
                    )}

                    {/* Extra Tables for Experience/Exposure */}
                    {extraTables && extraTables.length > 0 && (
                      <div className="border-t border-gray-200 p-4">
                        <h4 className="mb-3 text-sm font-semibold text-gray-800">Additional Activities</h4>
                        <div className="space-y-3">
                          {extraTables.map((table, tableIndex) => (
                            <div key={tableIndex} className="rounded-md border border-gray-200 bg-white p-3">
                              <div className="grid grid-cols-1 gap-3 text-sm md:grid-cols-4">
                                <div>
                                  <span className="font-medium text-gray-500">Activity:</span> <span className="text-gray-800">{table.activity || 'N/A'}</span>
                                </div>
                                <div>
                                  <span className="font-medium text-gray-500">Type:</span> <span className="text-gray-800">{table.type || 'N/A'}</span>
                                </div>
                                <div>
                                  <span className="font-medium text-gray-500">Status:</span> <span className="text-gray-800">{table.completionStatus || table.status || 'N/A'}</span>
                                </div>
                                <div>
                                  <span className="font-medium text-gray-500">Score:</span> <span className="text-gray-800">{table.score || 'N/A'}</span>
                                </div>
                              </div>
                            </div>
                          ))}
                        </div>
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

export default ManagerDashboard;

function ProfileModal({ open, user, onClose }) {
  const [currentPassword, setCurrentPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [departmentLocal, setDepartmentLocal] = useState(null);
  const [positionLocal, setPositionLocal] = useState(null);
  useEffect(() => {
    let mounted = true;
    async function fetchLookups() {
      try {
        // Fetch departments if department not provided
        if (!user?.department_name && user?.department_id) {
          const depts = await apiRequest('/api/lookup/departments');
          if (!mounted) return;
          const found = Array.isArray(depts) && depts.find(d => String(d.id) === String(user.department_id));
          if (found) setDepartmentLocal(found);
        }

        // Fetch positions if position not provided
        if (!user?.position_title && user?.position_id) {
          const positions = await apiRequest('/api/lookup/positions');
          if (!mounted) return;
          const foundPos = Array.isArray(positions) && positions.find(p => String(p.id) === String(user.position_id));
          if (foundPos) setPositionLocal(foundPos);
        }
        } catch {
          // ignore lookup errors; modal will fallback to user fields
        }
    }
    fetchLookups();
    return () => { mounted = false; };
  }, [user]);

  if (!open || !user) return null;

  async function handleChangePassword(e) {
    e.preventDefault();
    setError('');
    setSuccess('');

    if (!currentPassword || !newPassword || !confirmPassword) {
      setError('Please fill all fields');
      return;
    }
    if (newPassword !== confirmPassword) {
      setError('New password and confirmation do not match');
      return;
    }

    setLoading(true);
    try {
      await apiRequest('/api/auth/change-password', {
        method: 'POST',
        body: JSON.stringify({ currentPassword, newPassword })
      });
      setSuccess('Password changed successfully');
      setCurrentPassword('');
      setNewPassword('');
      setConfirmPassword('');
    } catch (err) {
      setError(err.message || 'Failed to change password');
    } finally {
      setLoading(false);
    }
  }

  const profileRows = [
    ['Name', user.name],
    ['Employee ID', user.employee_id || user.employee_code || '-'],
    ['Email', user.email || user.username || '-'],
    ['Department', departmentLocal?.name || user.department_name || user.department || '-'],
    ['Position', positionLocal?.title || user.position_title || user.position || '-'],
    ['Role', user.role],
  ];

  return (
    <Dialog
      open
      title="Profile"
      onDismiss={onClose}
      size="md"
      bodyClassName="p-0"
      headerExtra={<span className="text-sm text-gray-500">{user.role} information</span>}
    >
      <section className="px-5 py-5">
        <dl className="grid grid-cols-1 gap-x-8 gap-y-3 text-sm sm:grid-cols-2">
          {profileRows.map(([label, value]) => (
            <div key={label}>
              <dt className="text-xs text-gray-500">{label}</dt>
              <dd className="mt-0.5 break-words font-medium text-gray-800">{value}</dd>
            </div>
          ))}
        </dl>
      </section>

      <section className="border-t border-gray-200 px-5 py-5">
        <form onSubmit={handleChangePassword}>
          <h4 className="mb-3 text-sm font-semibold text-gray-800">Change password</h4>
          {error && <div className={`mb-4 ${ALERT_ERROR}`} role="alert">{error}</div>}
          {success && <div className={`mb-4 ${ALERT_SUCCESS}`} role="status">{success}</div>}

          <div className="space-y-3">
            <div>
              <label htmlFor="mgr-pw-current" className={LABEL}>Current password</label>
              <input
                id="mgr-pw-current"
                type="password"
                autoComplete="current-password"
                placeholder="Current password"
                value={currentPassword}
                onChange={(e) => setCurrentPassword(e.target.value)}
                className={INPUT}
              />
            </div>
            <div>
              <label htmlFor="mgr-pw-new" className={LABEL}>New password</label>
              <input
                id="mgr-pw-new"
                type="password"
                autoComplete="new-password"
                placeholder="New password"
                value={newPassword}
                onChange={(e) => setNewPassword(e.target.value)}
                className={INPUT}
              />
            </div>
            <div>
              <label htmlFor="mgr-pw-confirm" className={LABEL}>Confirm new password</label>
              <input
                id="mgr-pw-confirm"
                type="password"
                autoComplete="new-password"
                placeholder="Confirm new password"
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                className={INPUT}
              />
            </div>
          </div>

          <div className="mt-4 flex justify-end gap-2">
            <button type="button" onClick={onClose} className={BTN_SECONDARY}>Close</button>
            <button type="submit" disabled={loading} className={BTN_PRIMARY}>
              {loading && <Spinner />}
              {loading ? 'Saving…' : 'Change password'}
            </button>
          </div>
        </form>
      </section>
    </Dialog>
  );
}
