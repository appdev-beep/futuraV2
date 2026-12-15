// src/pages/Supervisor/SupervisorDashboard.jsx
import { useCallback, useEffect, useMemo, useState } from 'react';
import { apiRequest } from '../../api/client';
import { useNavigate } from 'react-router-dom';
import {
  ClipboardDocumentCheckIcon,
  BookOpenIcon,
  ArrowRightOnRectangleIcon,
  ArrowDownTrayIcon,
  BellIcon,
  CalendarDaysIcon,
  Squares2X2Icon,
  ClockIcon,
  UserIcon,
  BriefcaseIcon,
  CheckCircleIcon,
  PencilSquareIcon,
  PlusIcon,
  ChevronDownIcon,
  ChevronRightIcon,
  ExclamationTriangleIcon,
  InformationCircleIcon,
  MagnifyingGlassIcon,
  XMarkIcon,
} from '@heroicons/react/24/outline';

import '../../index.css';
import '../../App.css';
import SupervisorCL from './SupervisorCL';
import SupervisorIDP from './SupervisorIDP';
import { RoleSwitcher } from '../../components';
import {
  SidebarShell,
  SidebarBrand,
  MenuButton,
  PanelShortcuts,
  PanelHeader,
  StatCard,
  FilterTabs,
  ModuleTag,
  Spinner,
  Dialog,
  Th,
  Td,
} from '../../components/DashboardUI';
import {
  ALERT_ERROR,
  ALERT_SUCCESS,
  BADGE,
  BADGE_TONES,
  BTN_LINK,
  BTN_PRIMARY,
  BTN_ROW,
  BTN_ROW_DANGER,
  BTN_SECONDARY,
  CARD,
  INPUT,
  LABEL,
  LOGOUT_BUTTON_BLUE,
  RIGHT_PANEL,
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

// Sidebar sub-items (status sections) sit under the module buttons; their active
// state uses the same blue-700 highlight as the module buttons.
const SUBNAV_FOCUS = 'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white';
function subNavItemClass(active) {
  return (
    `flex w-full items-center justify-between gap-2 rounded-md px-3 py-2 text-left text-xs font-medium transition-colors duration-150 ${SUBNAV_FOCUS} ` +
    (active ? 'bg-blue-700 text-white' : 'text-blue-100 hover:bg-blue-800 hover:text-white')
  );
}
const SUBNAV_GROUP =
  `flex w-full items-center justify-between gap-2 rounded-md px-3 py-2 text-left text-xs font-medium transition-colors duration-150 hover:bg-blue-800 hover:text-white ${SUBNAV_FOCUS}`;
const NAV_COUNT = 'rounded-md bg-blue-700 px-1.5 py-0.5 text-[10px] font-semibold tabular-nums text-white';
const NAV_START =
  `mt-2 flex w-full items-center gap-2 rounded-md border border-blue-800 px-3 py-2 text-left text-xs font-medium text-blue-100 transition-colors duration-150 hover:bg-blue-800 hover:text-white ${SUBNAV_FOCUS}`;
const NAV_HEADING = 'mb-1 mt-2 px-3 text-[11px] font-semibold uppercase tracking-wide text-blue-200';
const BTN_SECONDARY_ACTIVE =
  'inline-flex h-9 items-center justify-center gap-2 rounded-md border border-blue-600/40 bg-blue-50 px-4 text-sm font-medium text-blue-600 ' +
  `transition-colors duration-150 hover:bg-blue-50/70 ${SUBNAV_FOCUS}`;

const SCORING_GUIDE = [
  { score: 5, description: 'Exceptional & Completed: Exceeded expectations, demonstrated mastery beyond the target level. Project/activity is completed, and impact is notable.', status: 'Completed & Exceeded Competency' },
  { score: 4, description: 'Advanced & Completed: Fully met expectations with proficiency at or slightly above the target level. The project/activity is fully completed.', status: 'Completed & Above Target Expectation' },
  { score: 3, description: 'Proficient & Completed: Met most expectations, demonstrated proficiency at the target level. The project/activity is fully completed.', status: 'Completed & Met Expectations' },
  { score: 2, description: 'Developing & Incomplete: Some progress made, but competency is below the target level. The project/activity is incomplete or partially completed.', status: 'In Progress (50-79% Completed)' },
  { score: 1, description: 'Basic & Not Started: Little to no progress in competency development. The project/activity is not started or significantly behind schedule.', status: 'Not Started/In Progress (<50%)' }
];

const DEVELOPMENT_TYPES = ['Education', 'Experience', 'Exposure'];

function SupervisorDashboard() {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [idpByStatus, setIdpByStatus] = useState({});
  const [clByStatus, setClByStatus] = useState({});
  const [idpEmployees, setIdpEmployees] = useState([]);
  const [allEmployees, setAllEmployees] = useState([]);
  const [selectedEmployee, setSelectedEmployee] = useState('ALL');
  const [employeeSearchTerm, setEmployeeSearchTerm] = useState('');
  const [notifications, setNotifications] = useState([]);
  const [notificationFilter, setNotificationFilter] = useState('ALL'); // 'ALL' | 'CL' | 'IDP'
  const [recentActions, setRecentActions] = useState([]);
  const [recentFilter, setRecentFilter] = useState('ALL'); // 'ALL' | 'CL' | 'IDP'

  const [activePage, setActivePage] = useState('CL'); // 'CL' or 'IDP'
  const [activeSection, setActiveSection] = useState('ALL');
  const [activeIDPSection, setActiveIDPSection] = useState('ALL');
  const [showFullRecentActions, setShowFullRecentActions] = useState(false);
  const [showFullNotifications, setShowFullNotifications] = useState(false);
  const [showClAction, setShowClAction] = useState(false);
  const [showClInReview, setShowClInReview] = useState(false);
  const [showIdpAction, setShowIdpAction] = useState(false);
  const [showIdpInReview, setShowIdpInReview] = useState(false);
  const [navOpen, setNavOpen] = useState(false);
  
  // Date search state
  const [dateSearch, setDateSearch] = useState({
    startDate: '',
    endDate: '',
    enabled: false
  });
  const [showDateSearch, setShowDateSearch] = useState(false);
  
  // Pagination state
  const [currentPage, setCurrentPage] = useState(1);
  const [itemsPerPage, setItemsPerPage] = useState(10);
  const [totalItems, setTotalItems] = useState(0);
  
  // Pagination for Recent Actions (right sidebar)
  const [recentPage, setRecentPage] = useState(1);
  const RECENT_PAGE_SIZE = 10;

  const [modalState, setModalState] = useState({
    open: false,
    title: '',
    message: '',
    showCancel: false,
    confirmText: 'OK',
    cancelText: 'Cancel',
    onConfirm: null,
  });

  const [notificationModalState, setNotificationModalState] = useState({
    open: false,
    notification: null,
  });

  const [profileModalOpen, setProfileModalOpen] = useState(false);

  // Export modal state
  const [exportModal, setExportModal] = useState({
    open: false,
    loading: false,
    startDate: '',
    endDate: '',
    module: 'CL',
    selectedStatus: 'ALL',
    employee: 'ALL'
  });

  // ...removed IDP creation modal state and logic. IDP creation is now handled only in CreateIDPPage.jsx



  const [department, setDepartment] = useState(null);
  const [position, setPosition] = useState(null);

  // Dynamically build CL and IDP status sections based on department.has_am
  const CL_STATUS_SECTIONS = useMemo(() => {
    const sections = [
      { key: 'DRAFT', label: 'Returned for Review', icon: PencilSquareIcon },
      { key: 'PENDING_EMPLOYEE', label: 'For Approval by Employee', icon: UserIcon },
      { key: 'PENDING_HR', label: 'For Approval by HR', icon: BriefcaseIcon },
    ];
    if (department && department.has_am) {
      sections.push({ key: 'PENDING_AM', label: 'For Approval by Assistant Manager', icon: ClockIcon });
    }
    sections.push({ key: 'PENDING_MANAGER', label: 'For Approval by Manager', icon: ClockIcon });
    sections.push({ key: 'APPROVED', label: 'Approved', icon: CheckCircleIcon });
    return sections;
  }, [department]);

  const IDP_STATUS_SECTIONS = useMemo(() => {
    const sections = [
      { key: 'DRAFT', label: 'Drafts', icon: PencilSquareIcon },
      { key: 'RETURNED', label: 'Returned for Review', icon: PencilSquareIcon },
      { key: 'PENDING_EMPLOYEE', label: 'For Approval by Employee', icon: UserIcon },
      { key: 'PENDING_HR', label: 'For Approval by HR', icon: BriefcaseIcon },
    ];
    if (department && department.has_am) {
      sections.push({ key: 'PENDING_AM', label: 'For Approval by Assistant Manager', icon: ClockIcon });
    }
    // Supervisor needs a dedicated section to see IDPs marked "For Completion"
    // so they can browse and update those forms.
    sections.push({ key: 'FOR_COMPLETION', label: 'For Completion', icon: ClockIcon });
    sections.push({ key: 'PENDING_MANAGER', label: 'For Approval by Manager', icon: ClockIcon });
    sections.push({ key: 'CYCLE_COMPLETED', label: 'Cycle Completed', icon: CheckCircleIcon });
    return sections;
  }, [department]);

  // Filter data by selected employee, search term, and date range
  const filteredClByStatus = useMemo(() => {
    let baseFiltered;
    if (selectedEmployee === 'ALL' && !employeeSearchTerm.trim()) {
      baseFiltered = clByStatus;
    } else {
      baseFiltered = {};
      for (const [status, items] of Object.entries(clByStatus)) {
        baseFiltered[status] = (items || []).filter(item => {
          // If specific employee is selected, filter by that
          if (selectedEmployee !== 'ALL') {
            return String(item.employee_id) === String(selectedEmployee) ||
                   String(item.employee_code) === String(selectedEmployee);
          }
          
          // If search term is provided, filter by search
          if (employeeSearchTerm.trim()) {
            const searchTerm = employeeSearchTerm.toLowerCase().trim();
            const employee = allEmployees.find(emp => 
              String(emp.employee_id) === String(item.employee_id) ||
              String(emp.employee_code) === String(item.employee_code)
            );
            
            return (employee?.name || '').toLowerCase().includes(searchTerm) ||
                   String(item.employee_id || '').toLowerCase().includes(searchTerm) ||
                   String(item.employee_code || '').toLowerCase().includes(searchTerm);
          }
          
          return true;
        });
      }
    }
    
    // Apply date filtering if enabled
    if (dateSearch.enabled && (dateSearch.startDate || dateSearch.endDate)) {
      const dateFiltered = {};
      for (const [status, items] of Object.entries(baseFiltered)) {
        dateFiltered[status] = (items || []).filter(item => {
          const itemDate = new Date(item.created_at || item.submitted_at);
          const startDate = dateSearch.startDate ? new Date(dateSearch.startDate) : null;
          const endDate = dateSearch.endDate ? new Date(dateSearch.endDate + 'T23:59:59') : null;
          
          if (startDate && itemDate < startDate) return false;
          if (endDate && itemDate > endDate) return false;
          return true;
        });
      }
      return dateFiltered;
    }
    
    return baseFiltered;
  }, [clByStatus, selectedEmployee, employeeSearchTerm, allEmployees, dateSearch]);

  // Paginated data for current section
  const paginatedClData = useMemo(() => {
    if (activeSection === 'ALL') {
      // For 'ALL' section, we need to paginate across all statuses
      const allItems = [];
      CL_STATUS_SECTIONS.forEach(({ key }) => {
        const items = filteredClByStatus[key] || [];
        allItems.push(...items.map(item => ({ ...item, section: key })));
      });
      
      const startIndex = (currentPage - 1) * itemsPerPage;
      const endIndex = startIndex + itemsPerPage;
      setTotalItems(allItems.length);
      
      return allItems.slice(startIndex, endIndex);
    } else {
      // For specific section
      const items = filteredClByStatus[activeSection] || [];
      const startIndex = (currentPage - 1) * itemsPerPage;
      const endIndex = startIndex + itemsPerPage;
      setTotalItems(items.length);
      
      return items.slice(startIndex, endIndex);
    }
  }, [filteredClByStatus, activeSection, currentPage, itemsPerPage, CL_STATUS_SECTIONS]);

  // Reset pagination when section or filter changes
  useEffect(() => {
    setCurrentPage(1);
  }, [activeSection, selectedEmployee, employeeSearchTerm, dateSearch]);

  const filteredIdpByStatus = useMemo(() => {
    let baseFiltered;
    if (selectedEmployee === 'ALL' && !employeeSearchTerm.trim()) {
      baseFiltered = idpByStatus;
    } else {
      baseFiltered = {};
      for (const [status, items] of Object.entries(idpByStatus)) {
        baseFiltered[status] = (items || []).filter(item => {
          // If specific employee is selected, filter by that
          if (selectedEmployee !== 'ALL') {
            return String(item.employee_id) === String(selectedEmployee) ||
                   String(item.employee_code) === String(selectedEmployee);
          }
          
          // If search term is provided, filter by search
          if (employeeSearchTerm.trim()) {
            const searchTerm = employeeSearchTerm.toLowerCase().trim();
            const employee = allEmployees.find(emp => 
              String(emp.employee_id) === String(item.employee_id) ||
              String(emp.employee_code) === String(item.employee_code)
            );
            
            return (employee?.name || '').toLowerCase().includes(searchTerm) ||
                   String(item.employee_id || '').toLowerCase().includes(searchTerm) ||
                   String(item.employee_code || '').toLowerCase().includes(searchTerm);
          }
          
          return true;
        });
      }
    }
    
    // Apply date filtering if enabled
    if (dateSearch.enabled && (dateSearch.startDate || dateSearch.endDate)) {
      const dateFiltered = {};
      for (const [status, items] of Object.entries(baseFiltered)) {
        dateFiltered[status] = (items || []).filter(item => {
          const itemDate = new Date(item.created_at || item.submitted_at);
          const startDate = dateSearch.startDate ? new Date(dateSearch.startDate) : null;
          const endDate = dateSearch.endDate ? new Date(dateSearch.endDate + 'T23:59:59') : null;
          
          if (startDate && itemDate < startDate) return false;
          if (endDate && itemDate > endDate) return false;
          return true;
        });
      }
      return dateFiltered;
    }
    
    return baseFiltered;
  }, [idpByStatus, selectedEmployee, employeeSearchTerm, allEmployees, dateSearch]);

  const filteredIdpEmployees = useMemo(() => {
    let baseFiltered;
    if (selectedEmployee === 'ALL' && !employeeSearchTerm.trim()) {
      baseFiltered = idpEmployees;
    } else {
      baseFiltered = (idpEmployees || []).filter(emp => {
        // If specific employee is selected, filter by that
        if (selectedEmployee !== 'ALL') {
          return String(emp.id) === String(selectedEmployee) ||
                 String(emp.employee_id) === String(selectedEmployee) ||
                 String(emp.employee_code) === String(selectedEmployee);
        }
        
        // If search term is provided, filter by search
        if (employeeSearchTerm.trim()) {
          const searchTerm = employeeSearchTerm.toLowerCase().trim();
          return (emp.name || '').toLowerCase().includes(searchTerm) ||
                 String(emp.employee_id || '').toLowerCase().includes(searchTerm) ||
                 String(emp.employee_code || '').toLowerCase().includes(searchTerm);
        }
        
        return true;
      });
    }
    
    // Note: IDP employees don't have creation/submission dates to filter by
    // Date filtering is applied to actual IDP records in filteredIdpByStatus
    return baseFiltered;
  }, [idpEmployees, selectedEmployee, employeeSearchTerm]);

  // Update summary calculations to use filtered data
  const filteredSummary = useMemo(() => {
    return {
      clPending: (filteredClByStatus?.PENDING_AM?.length || 0) + (filteredClByStatus?.PENDING_MANAGER?.length || 0),
      clApproved: (filteredClByStatus?.APPROVED?.length || 0),
      clReturned: (filteredClByStatus?.DRAFT?.length || 0) + (filteredClByStatus?.RETURNED?.length || 0),
    };
  }, [filteredClByStatus]);

  const filteredIdpSummary = useMemo(() => {
    return {
      idpCreation: filteredIdpEmployees.length,
      idpPending: (filteredIdpByStatus?.PENDING_AM?.length || 0) + (filteredIdpByStatus?.PENDING_MANAGER?.length || 0),
      idpCycleCompleted: (filteredIdpByStatus?.CYCLE_COMPLETED?.length || 0),
      idpReturned: (filteredIdpByStatus?.RETURNED?.length || 0),
      idpDrafts: (filteredIdpByStatus?.DRAFT?.length || 0),
    };
  }, [filteredIdpByStatus, filteredIdpEmployees]);

  useEffect(() => {
    const supervisorRoles = ['Supervisor', 'AM', 'Manager', 'HR'];
    const stored = localStorage.getItem('user');
    if (!stored) {
      window.location.href = '/futura/login';
      return;
    }

    const parsed = JSON.parse(stored);
    const myRoles = Array.isArray(parsed.roles) && parsed.roles.length ? parsed.roles : [parsed.role];
    if (!myRoles.some((r) => supervisorRoles.includes(r))) {
      window.location.href = '/';
      return;
    }

    setUser(parsed);

    // Fetch department info for the user
    async function fetchDepartment() {
      try {
        const departments = await apiRequest('/api/lookup/departments');
        const dept = departments.find((d) => d.id === parsed.department_id);
        setDepartment(dept || null);
        // fetch positions and set user's position
        try {
          const positions = await apiRequest('/api/lookup/positions');
          const pos = positions.find(p => p.id === parsed.position_id);
          setPosition(pos || null);
        } catch (err) {
          setPosition(null);
        }
      } catch {
        setDepartment(null);
      }
    }
    fetchDepartment();
  }, []);

  const navigate = useNavigate();

  // Load employees under this supervisor
  async function loadEmployees() {
    if (!user) return;
    try {
      const employees = await apiRequest('/api/users/supervisor/employees');
      setAllEmployees(employees || []);
    } catch (err) {
      console.error('Failed to load employees:', err);
      setAllEmployees([]);
    }
  }

  // Load dashboard data; exposed so child components can trigger a refresh without reloading the page
  async function loadDashboard(preserveScroll = false) {
    if (!user) return;
    const scrollPosition = preserveScroll ? window.scrollY : 0;
    try {
      setLoading(true);
      const [, clGrouped, idpCreation, idpGrouped] = await Promise.all([
        apiRequest('/api/cl/supervisor/summary'),
        apiRequest('/api/cl/supervisor/all'),
        apiRequest('/api/idp/supervisor/for-creation'),
        apiRequest('/api/idp/supervisor/grouped'),
      ]);

      setClByStatus(clGrouped || {});
      setIdpEmployees(idpCreation || []);

      // Calculate summary from grouped IDPs
      setIdpByStatus(idpGrouped || {});
    } catch (err) {
      console.error(err);
      setError('Failed to load Supervisor dashboard data.');
    } finally {
      setLoading(false);
      // Restore scroll position if preserving
      if (preserveScroll && scrollPosition > 0) {
        setTimeout(() => window.scrollTo(0, scrollPosition), 100);
      }
    }
  }

  useEffect(() => {
    loadDashboard();
    loadEmployees();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [user]);

  // Clamp recent actions page when list or filter changes
  useEffect(() => {
    const total = Math.max(1, Math.ceil((recentActions || []).length / RECENT_PAGE_SIZE));
    if (recentPage > total) setRecentPage(total);
    if (recentPage < 1) setRecentPage(1);
  }, [recentActions, recentFilter, recentPage]);

  // Notifications (polling)
  useEffect(() => {
    if (!user) return;

    let timer;

    async function loadNotifications() {
      try {
        const query = notificationFilter === 'ALL' ? '' : `?module=${notificationFilter}`;
        const data = await apiRequest(`/api/notifications${query}`);
        setNotifications(data || []);
      } catch (err) {
        console.error('Failed to load notifications', err);
      }
    }

    loadNotifications();
    timer = setInterval(loadNotifications, 15000);

    return () => clearInterval(timer);
  }, [user, notificationFilter]);


  // Recent actions
  const loadRecentActions = useCallback(async () => {
    if (!user) return;
    
    try {
      const query = recentFilter === 'ALL' ? '' : `?module=${recentFilter}`;
      const data = await apiRequest(`/api/recent-actions${query}`);
      setRecentActions(data || []);
    } catch (err) {
      console.error('Failed to load recent actions', err);
    }
  }, [user, recentFilter]);

  useEffect(() => {
    loadRecentActions();
  }, [loadRecentActions]);

  // Clear date search
  function clearDateSearch() {
    setDateSearch({ startDate: '', endDate: '', enabled: false });
    setShowDateSearch(false);
  }

  // Apply date search
  function applyDateSearch() {
    if (dateSearch.startDate || dateSearch.endDate) {
      setDateSearch(prev => ({ ...prev, enabled: true }));
    }
  }

  function logout() {
    openModal({
      title: 'Confirm Logout',
      message: 'Are you sure you want to logout? Any unsaved changes will be lost.',
      showCancel: true,
      confirmText: 'Logout',
      cancelText: 'Cancel',
      onConfirm: () => {
        localStorage.clear();
        window.location.href = '/futura/login';
      },
    });
  }

  function goTo(url) {
    // Always use SPA navigation, never reload the page
    navigate(url);
  }

  function openModal(options) {
    setModalState({
      open: true,
      title: options.title || '',
      message: options.message || '',
      showCancel: options.showCancel || false,
      confirmText: options.confirmText || (options.showCancel ? 'Confirm' : 'OK'),
      cancelText: options.cancelText || 'Cancel',
      onConfirm: options.onConfirm || null,
    });
  }

  function closeModal() {
    setModalState((prev) => ({
      ...prev,
      open: false,
      onConfirm: null,
      showCancel: false,
    }));
  }

  async function handleModalConfirm() {
    const fn = modalState.onConfirm;
    closeModal();
    if (fn) await fn();
  }

  async function handleDeleteCL(clId) {
    openModal({
      title: 'Delete CL',
      message: 'Are you sure you want to delete this CL? This action cannot be undone. All associated data will be permanently removed.',
      showCancel: true,
      confirmText: 'Delete',
      cancelText: 'Cancel',
      onConfirm: async () => {
        try {
          await apiRequest(`/api/cl/${clId}`, { method: 'DELETE' });
          openModal({
            title: 'Deleted',
            message: 'CL deleted successfully. The action has been logged in your Recent Actions.',
            showCancel: false,
            confirmText: 'OK',
            onConfirm: () => {
              loadDashboard(true);
              loadRecentActions(); // Refresh recent actions to show the deletion
            },
          });
        } catch (err) {
          console.error(err);
          openModal({
            title: 'Error',
            message: err.message || 'Failed to delete CL.',
            showCancel: false,
            confirmText: 'OK',
          });
        }
      },
    });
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

  async function handleRecentActionClick(action) {
    // If action is a deletion, show when it was deleted
    if (action.title && action.title.toLowerCase().includes('deleted')) {
      openModal({
        title: 'Recent Action Details',
        message: `${action.title}\n\n${action.description || ''}\n\nDeleted at: ${new Date(action.created_at).toLocaleString()}`,
        showCancel: false,
        confirmText: 'OK',
      });
      return;
    }
    
    // Always navigate using SPA without page refresh
    const url = action.url || '/supervisor';
    const separator = url.includes('?') ? '&' : '?';
    navigate(`${url}${separator}viewOnly=true`);
  }

  async function proceedToNotificationLink(n) {
    setNotificationModalState({ open: false, notification: null });

    const token = localStorage.getItem('token');
    if (!token) {
      // No auth token — force login before navigating
      window.location.href = '/futura/login';
      return;
    }

    try {
      if (n?.id) {
        await apiRequest(`/api/notifications/${n.id}/read`, { method: 'PATCH' });
        // Update notifications without reloading entire dashboard
        const data = await apiRequest('/api/notifications');
        setNotifications(data || []);
      }
    } catch (err) {
      console.error('Failed to mark notification as read', err);
      // If the server responded with 401/403, token is invalid/expired — redirect to login
      if (err && (err.status === 401 || err.status === 403)) {
        // Clear stored auth and force login
        localStorage.removeItem('token');
        localStorage.removeItem('user');
        window.location.href = '/futura/login';
        return;
      }
      // For other errors, continue to navigate to the URL — it may still work client-side
    }

    // Navigate using SPA without page refresh
    const baseUrl = n?.url || '/supervisor';
    // Ensure we open the form in view-only mode so supervisors can see it regardless of current workflow state
    const hasViewFlag = baseUrl.includes('viewOnly=') || baseUrl.includes('forceView=');
    const separator = baseUrl.includes('?') ? '&' : '?';
    const url = hasViewFlag ? baseUrl : `${baseUrl}${separator}viewOnly=true`;
    navigate(url);
  }

  function closeNotificationModal() {
    setNotificationModalState({ open: false, notification: null });
    // Modal stays closed without refresh
  }

  // Export functions
  function openExportModal() {
    const today = new Date().toISOString().split('T')[0];
    const thirtyDaysAgo = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0];
    setExportModal({
      open: true,
      loading: false,
      startDate: thirtyDaysAgo,
      endDate: today,
      module: activePage,
      selectedStatus: 'ALL',
      employee: selectedEmployee
    });
  }

  function closeExportModal() {
    setExportModal({
      open: false,
      loading: false,
      startDate: '',
      endDate: '',
      module: 'CL',
      selectedStatus: 'ALL',
      employee: 'ALL'
    });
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
      
      const queryParams = new URLSearchParams({
        startDate,
        endDate
      });
      
      // Add status filter if not ALL
      if (selectedStatus !== 'ALL') {
        queryParams.set('status', selectedStatus);
      }
      
      // Add employee filter if specific employee is selected
      if (employee !== 'ALL') {
        queryParams.set('employee_id', employee);
      }
      
      // Try supervisor-specific export endpoints
      const endpoint = module === 'CL' ? '/api/cl/supervisor/export' : '/api/idp/supervisor/export';
      const response = await fetch(`${import.meta.env.VITE_API_BASE_URL}${endpoint}?${queryParams}`, {
        headers: {
          'Authorization': `Bearer ${localStorage.getItem('token')}`
        }
      });
      
      if (!response.ok) {
        let errorMessage = 'Export failed';
        try {
          const error = await response.json();
          errorMessage = error.message || 'Export failed';
        } catch {
          errorMessage = `Export failed: ${response.status} ${response.statusText}`;
        }
        throw new Error(errorMessage);
      }
      
      const csvData = await response.text();
      
      // Create and download the file
      const blob = new Blob([csvData], { type: 'text/csv;charset=utf-8;' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      const employeeLabel = employee !== 'ALL' 
        ? allEmployees.find(emp => 
            String(emp.employee_id) === String(employee) ||
            String(emp.employee_code) === String(employee) ||
            String(emp.id) === String(employee)
          )?.name || 'Employee'
        : 'AllEmployees';
      a.download = `${module}_Export_${employeeLabel}_${startDate}_${endDate}.csv`;
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      URL.revokeObjectURL(url);
      
      closeExportModal();
    } catch (error) {
      console.error('Export failed:', error);
      alert('Export failed: ' + error.message);
    } finally {
      setExportModal(prev => ({ ...prev, loading: false }));
    }
  }

  async function handleMarkAllAsRead() {
    try {
      const token = localStorage.getItem('token');
      await fetch(`${import.meta.env.VITE_API_BASE_URL}/api/notifications/mark-all-read`, {
        method: 'PATCH',
        headers: {
          'Authorization': `Bearer ${token}`
        }
      });
      // Reload notifications to update the list
      const query = notificationFilter === 'ALL' ? '' : `?module=${notificationFilter}`;
      const data = await apiRequest(`/api/notifications${query}`);
      setNotifications(data || []);
    } catch (err) {
      console.error('Failed to mark all notifications as read:', err);
    }
  }

  // ...removed openIDPModal and all IDP creation logic. Use navigation to CreateIDPPage.jsx for IDP creation.

  const unreadCount = useMemo(() => {
    return (notifications || []).filter(
      (n) => String(n.status || '').toLowerCase() === 'unread'
    ).length;
  }, [notifications]);

  const sectionCounts = useMemo(() => {
    const counts = { ALL: 0 };
    for (const s of CL_STATUS_SECTIONS) {
      counts[s.key] = (filteredClByStatus?.[s.key] || []).length;
      counts.ALL += counts[s.key];
    }
    return counts;
  }, [filteredClByStatus, CL_STATUS_SECTIONS]);

  // Grouped counts for CL (using filtered data)
  const clActionRequiredCount = useMemo(() => {
    const draft = (filteredClByStatus?.DRAFT || []).length;
    const returned = (filteredClByStatus?.RETURNED || []).length;
    return draft + returned;
  }, [filteredClByStatus]);
  const clInReviewCount = useMemo(() => {
    return (filteredClByStatus?.PENDING_EMPLOYEE?.length || 0)
      + (filteredClByStatus?.PENDING_HR?.length || 0)
      + (filteredClByStatus?.PENDING_MANAGER?.length || 0)
      + (filteredClByStatus?.PENDING_AM?.length || 0);
  }, [filteredClByStatus]);
  const clApprovedCount = useMemo(() => (filteredClByStatus?.APPROVED?.length || 0), [filteredClByStatus]);

  const idpSectionCounts = useMemo(() => {
    const counts = { ALL: 0 };
    for (const s of IDP_STATUS_SECTIONS) {
      counts[s.key] = (filteredIdpByStatus?.[s.key] || []).length;
      counts.ALL += counts[s.key];
    }
    return counts;
  }, [filteredIdpByStatus, IDP_STATUS_SECTIONS]);

  // Grouped counts for IDP (using filtered data)
  const idpActionRequiredCount = useMemo(() => {
    return (filteredIdpByStatus?.RETURNED?.length || 0)
      + (filteredIdpByStatus?.DRAFT?.length || 0)
      + (filteredIdpByStatus?.FOR_COMPLETION?.length || 0);
  }, [filteredIdpByStatus]);
  const idpInReviewCount = useMemo(() => {
    return (filteredIdpByStatus?.PENDING_EMPLOYEE?.length || 0)
      + (filteredIdpByStatus?.PENDING_HR?.length || 0)
      + (filteredIdpByStatus?.PENDING_MANAGER?.length || 0)
      + (filteredIdpByStatus?.PENDING_AM?.length || 0);
  }, [filteredIdpByStatus]);
  const idpApprovedCount = useMemo(() => (filteredIdpByStatus?.CYCLE_COMPLETED?.length || 0), [filteredIdpByStatus]);

  const activeLabel = useMemo(() => {
    if (activeSection === 'ALL') return 'All Competency Levelings';
    const s = CL_STATUS_SECTIONS.find((x) => x.key === activeSection);
    return s ? s.label : 'All Competency Levelings';
  }, [activeSection, CL_STATUS_SECTIONS]);

  if (!user) return null;

  return (
    <div className="flex h-screen bg-white text-gray-800">
      {/* LEFT SIDEBAR */}
      <SidebarShell
        tone="blue" open={navOpen} onClose={() => setNavOpen(false)} label="Supervisor navigation">
        <SidebarBrand tone="blue" subtitle={user.role} onClose={() => setNavOpen(false)} />

        <nav className="no-scrollbar flex-1 space-y-6 overflow-y-auto p-3">
          {/* Competency Leveling */}
          <div className="space-y-1">
            <button
              data-nav-item
              onClick={() => setActivePage('CL')}
              aria-current={activePage === 'CL' ? 'page' : undefined}
              className={navItemClass(activePage === 'CL', 'blue')}
            >
              <ClipboardDocumentCheckIcon className="h-5 w-5 shrink-0" aria-hidden="true" />
              <span>Competency Leveling</span>
            </button>

            <div>
              <p className={NAV_HEADING}>
                CL Sections
              </p>
              <button
                data-nav-item
                type="button"
                onClick={() => { setActivePage('CL'); setActiveSection('ALL'); }}
                className={subNavItemClass(activeSection === 'ALL')}
              >
                <span className="flex items-center gap-2">
                  <Squares2X2Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                  All
                </span>
                <span className={NAV_COUNT}>
                  {sectionCounts.ALL || 0}
                </span>
              </button>
              {/* Grouped: Action Required */}
              <div className="mt-1 space-y-1">
                <button
                  type="button"
                  onClick={() => setShowClAction((v) => !v)}
                  aria-expanded={showClAction}
                  className={`${SUBNAV_GROUP} ${showClAction ? 'text-white' : 'text-blue-100'}`}
                >
                  <span className="flex items-center gap-2">
                    {(showClAction ? <ChevronDownIcon className="h-4 w-4 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-4 w-4 shrink-0" aria-hidden="true" />)}
                    <ExclamationTriangleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    Action Required
                  </span>
                  <span className={NAV_COUNT}>{clActionRequiredCount}</span>
                </button>
                {showClAction && (
                  <div className="ml-6 space-y-1">
                    <button
                      data-nav-item
                      type="button"
                      onClick={() => { setActivePage('CL'); setActiveSection('DRAFT'); }}
                      className={subNavItemClass(activeSection === 'DRAFT')}
                    >
                      <span className="flex items-center gap-2">
                        <PencilSquareIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                        Returned for Review
                      </span>
                      <span className={NAV_COUNT}>{sectionCounts.DRAFT || 0}</span>
                    </button>
                    {clByStatus?.RETURNED && (
                      <button
                        data-nav-item
                        type="button"
                        onClick={() => { setActivePage('CL'); setActiveSection('RETURNED'); }}
                        className={subNavItemClass(activeSection === 'RETURNED')}
                      >
                        <span className="flex items-center gap-2"><PencilSquareIcon className="h-4 w-4 shrink-0" aria-hidden="true" />Returned</span>
                        <span className={NAV_COUNT}>{(clByStatus.RETURNED || []).length}</span>
                      </button>
                    )}
                  </div>
                )}

                {/* Grouped: In Review */}
                <button
                  type="button"
                  onClick={() => setShowClInReview((v) => !v)}
                  aria-expanded={showClInReview}
                  className={`${SUBNAV_GROUP} ${showClInReview ? 'text-white' : 'text-blue-100'}`}
                >
                  <span className="flex items-center gap-2">
                    {(showClInReview ? <ChevronDownIcon className="h-4 w-4 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-4 w-4 shrink-0" aria-hidden="true" />)}
                    <ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    In Review
                  </span>
                  <span className={NAV_COUNT}>{clInReviewCount}</span>
                </button>
                {showClInReview && (
                  <div className="ml-6 space-y-1">
                    <button
                      data-nav-item
                      type="button"
                      onClick={() => { setActivePage('CL'); setActiveSection('PENDING_EMPLOYEE'); }}
                      className={subNavItemClass(activeSection === 'PENDING_EMPLOYEE')}
                    >
                      <span className="flex items-center gap-2"><UserIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by Employee</span>
                      <span className={NAV_COUNT}>{sectionCounts.PENDING_EMPLOYEE || 0}</span>
                    </button>
                    <button
                      data-nav-item
                      type="button"
                      onClick={() => { setActivePage('CL'); setActiveSection('PENDING_HR'); }}
                      className={subNavItemClass(activeSection === 'PENDING_HR')}
                    >
                      <span className="flex items-center gap-2"><BriefcaseIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by HR</span>
                      <span className={NAV_COUNT}>{sectionCounts.PENDING_HR || 0}</span>
                    </button>
                    {department?.has_am ? (
                      <button
                        data-nav-item
                        type="button"
                        onClick={() => { setActivePage('CL'); setActiveSection('PENDING_AM'); }}
                        className={subNavItemClass(activeSection === 'PENDING_AM')}
                      >
                        <span className="flex items-center gap-2"><ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by Assistant Manager</span>
                        <span className={NAV_COUNT}>{sectionCounts.PENDING_AM || 0}</span>
                      </button>
                    ) : null}
                    <button
                      data-nav-item
                      type="button"
                      onClick={() => { setActivePage('CL'); setActiveSection('PENDING_MANAGER'); }}
                      className={subNavItemClass(activeSection === 'PENDING_MANAGER')}
                    >
                      <span className="flex items-center gap-2"><ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by Manager</span>
                      <span className={NAV_COUNT}>{sectionCounts.PENDING_MANAGER || 0}</span>
                    </button>
                  </div>
                )}

                {/* Approved */}
                <button
                  data-nav-item
                  type="button"
                  onClick={() => { setActivePage('CL'); setActiveSection('APPROVED'); }}
                  className={subNavItemClass(activeSection === 'APPROVED')}
                >
                  <span className="flex items-center gap-2"><CheckCircleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />Approved</span>
                  <span className={NAV_COUNT}>{clApprovedCount}</span>
                </button>
              </div>
              <button
                data-nav-item
                onClick={() => goTo('/cl/start')}
                className={NAV_START}
              >
                <PlusIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                <span>Start Competency Leveling</span>
              </button>
            </div>
          </div>

          {/* IDP */}
          <div className="space-y-1">
            <button
              data-nav-item
              onClick={() => setActivePage('IDP')}
              aria-current={activePage === 'IDP' ? 'page' : undefined}
              className={navItemClass(activePage === 'IDP', 'blue')}
            >
              <BookOpenIcon className="h-5 w-5 shrink-0" aria-hidden="true" />
              <span>IDP Leveling</span>
            </button>
            <div>
              <p className={NAV_HEADING}>
                IDP Sections
              </p>
              <button
                data-nav-item
                type="button"
                onClick={() => { setActivePage('IDP'); setActiveIDPSection('ALL'); }}
                className={subNavItemClass(activeIDPSection === 'ALL')}
              >
                <span className="flex items-center gap-2">
                  <Squares2X2Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                  All
                </span>
                <span className={NAV_COUNT}>
                  {idpSectionCounts.ALL || 0}
                </span>
              </button>
              <div className="mt-1 space-y-1">
                {/* Action Required */}
                <button
                  type="button"
                  onClick={() => setShowIdpAction((v) => !v)}
                  aria-expanded={showIdpAction}
                  className={`${SUBNAV_GROUP} ${showIdpAction ? 'text-white' : 'text-blue-100'}`}
                >
                  <span className="flex items-center gap-2">
                    {(showIdpAction ? <ChevronDownIcon className="h-4 w-4 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-4 w-4 shrink-0" aria-hidden="true" />)}
                    <ExclamationTriangleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    Action Required
                  </span>
                  <span className={NAV_COUNT}>{idpActionRequiredCount}</span>
                </button>
                {showIdpAction && (
                  <div className="ml-6 space-y-1">
                    <button
                      data-nav-item
                      type="button"
                      onClick={() => { setActivePage('IDP'); setActiveIDPSection('DRAFT'); }}
                      className={subNavItemClass(activeIDPSection === 'DRAFT')}
                    >
                      <span className="flex items-center gap-2"><PencilSquareIcon className="h-4 w-4 shrink-0" aria-hidden="true" />Drafts</span>
                      <span className={NAV_COUNT}>{idpSectionCounts.DRAFT || 0}</span>
                    </button>
                    <button
                      data-nav-item
                      type="button"
                      onClick={() => { setActivePage('IDP'); setActiveIDPSection('RETURNED'); }}
                      className={subNavItemClass(activeIDPSection === 'RETURNED')}
                    >
                      <span className="flex items-center gap-2"><PencilSquareIcon className="h-4 w-4 shrink-0" aria-hidden="true" />Returned for Review</span>
                      <span className={NAV_COUNT}>{idpSectionCounts.RETURNED || 0}</span>
                    </button>
                    <button
                      data-nav-item
                      type="button"
                      onClick={() => { setActivePage('IDP'); setActiveIDPSection('FOR_COMPLETION'); }}
                      className={subNavItemClass(activeIDPSection === 'FOR_COMPLETION')}
                    >
                      <span className="flex items-center gap-2"><ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Completion</span>
                      <span className={NAV_COUNT}>{idpSectionCounts.FOR_COMPLETION || 0}</span>
                    </button>
                  </div>
                )}

                {/* In Review */}
                <button
                  type="button"
                  onClick={() => setShowIdpInReview((v) => !v)}
                  aria-expanded={showIdpInReview}
                  className={`${SUBNAV_GROUP} ${showIdpInReview ? 'text-white' : 'text-blue-100'}`}
                >
                  <span className="flex items-center gap-2">
                    {(showIdpInReview ? <ChevronDownIcon className="h-4 w-4 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-4 w-4 shrink-0" aria-hidden="true" />)}
                    <ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    In Review
                  </span>
                  <span className={NAV_COUNT}>{idpInReviewCount}</span>
                </button>
                {showIdpInReview && (
                  <div className="ml-6 space-y-1">
                    <button
                      data-nav-item
                      type="button"
                      onClick={() => { setActivePage('IDP'); setActiveIDPSection('PENDING_EMPLOYEE'); }}
                      className={subNavItemClass(activeIDPSection === 'PENDING_EMPLOYEE')}
                    >
                      <span className="flex items-center gap-2"><UserIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by Employee</span>
                      <span className={NAV_COUNT}>{idpSectionCounts.PENDING_EMPLOYEE || 0}</span>
                    </button>
                    <button
                      data-nav-item
                      type="button"
                      onClick={() => { setActivePage('IDP'); setActiveIDPSection('PENDING_HR'); }}
                      className={subNavItemClass(activeIDPSection === 'PENDING_HR')}
                    >
                      <span className="flex items-center gap-2"><BriefcaseIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by HR</span>
                      <span className={NAV_COUNT}>{idpSectionCounts.PENDING_HR || 0}</span>
                    </button>
                    {department?.has_am ? (
                      <button
                        data-nav-item
                        type="button"
                        onClick={() => { setActivePage('IDP'); setActiveIDPSection('PENDING_AM'); }}
                        className={subNavItemClass(activeIDPSection === 'PENDING_AM')}
                      >
                        <span className="flex items-center gap-2"><ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by Assistant Manager</span>
                        <span className={NAV_COUNT}>{idpSectionCounts.PENDING_AM || 0}</span>
                      </button>
                    ) : null}
                    <button
                      data-nav-item
                      type="button"
                      onClick={() => { setActivePage('IDP'); setActiveIDPSection('PENDING_MANAGER'); }}
                      className={subNavItemClass(activeIDPSection === 'PENDING_MANAGER')}
                    >
                      <span className="flex items-center gap-2"><ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />For Approval by Manager</span>
                      <span className={NAV_COUNT}>{idpSectionCounts.PENDING_MANAGER || 0}</span>
                    </button>
                  </div>
                )}

                {/* Approved / Cycle Completed */}
                <button
                  data-nav-item
                  type="button"
                  onClick={() => { setActivePage('IDP'); setActiveIDPSection('CYCLE_COMPLETED'); }}
                  className={subNavItemClass(activeIDPSection === 'CYCLE_COMPLETED')}
                >
                  <span className="flex items-center gap-2"><CheckCircleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />Cycle Completed</span>
                  <span className={NAV_COUNT}>{idpApprovedCount}</span>
                </button>
              </div>
              <button
                data-nav-item
                onClick={() => goTo('/idp/start')}
                className={NAV_START}
              >
                <PlusIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                <span>Start IDP</span>
              </button>
            </div>
          </div>
        </nav>

        <div className="border-t border-blue-800 p-3">
          <button onClick={logout} className={LOGOUT_BUTTON_BLUE}>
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
              {activePage === 'CL' ? 'Competency Levelling' : 'IDP Leveling'}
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

          {/* Toolbar: employee filter, date search, export */}
          <div className="mb-6 flex flex-wrap items-center justify-between gap-3">
            {/* Employee Filter */}
            <div className="relative w-full sm:w-72">
              <label htmlFor="supervisor-employee-filter" className="sr-only">Search employee</label>
              <input
                id="supervisor-employee-filter"
                type="text"
                placeholder={selectedEmployee !== 'ALL'
                  ? `Filtered: ${allEmployees.find(emp =>
                      String(emp.employee_id) === String(selectedEmployee) ||
                      String(emp.employee_code) === String(selectedEmployee) ||
                      String(emp.id) === String(selectedEmployee)
                    )?.name || selectedEmployee}`
                  : "Search employee..."
                }
                value={employeeSearchTerm}
                onChange={(e) => {
                  setEmployeeSearchTerm(e.target.value);
                  if (selectedEmployee !== 'ALL') {
                    setSelectedEmployee('ALL');
                  }
                }}
                className={`${INPUT} pl-9 pr-9`}
              />
              <MagnifyingGlassIcon className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400" aria-hidden="true" />
              {(employeeSearchTerm || selectedEmployee !== 'ALL') && (
                <button
                  onClick={() => {
                    setEmployeeSearchTerm('');
                    setSelectedEmployee('ALL');
                  }}
                  aria-label="Clear employee filter"
                  className="absolute right-1.5 top-1/2 flex h-6 w-6 -translate-y-1/2 items-center justify-center rounded text-gray-400 transition-colors duration-150 hover:bg-gray-100 hover:text-gray-800"
                >
                  <XMarkIcon className="h-4 w-4" aria-hidden="true" />
                </button>
              )}

              {/* Search suggestions dropdown - only show when typing */}
              {employeeSearchTerm && selectedEmployee === 'ALL' && (
                <div className="absolute left-0 right-0 top-full z-50 mt-1 max-h-60 overflow-y-auto rounded-md border border-gray-200 bg-white shadow-md">
                  {allEmployees
                    .filter(emp => {
                      const searchTerm = employeeSearchTerm.toLowerCase().trim();
                      return (emp.name || '').toLowerCase().includes(searchTerm) ||
                             String(emp.employee_id || '').toLowerCase().includes(searchTerm) ||
                             String(emp.employee_code || '').toLowerCase().includes(searchTerm);
                    })
                    .slice(0, 10)
                    .map((emp) => (
                      <button
                        key={emp.id}
                        onClick={() => {
                          setSelectedEmployee(String(emp.employee_id) || String(emp.employee_code) || String(emp.id));
                          setEmployeeSearchTerm('');
                        }}
                        className="w-full border-b border-gray-100 px-3 py-2 text-left transition-colors duration-150 last:border-b-0 hover:bg-gray-50"
                      >
                        <div className="flex items-center justify-between">
                          <div>
                            <div className="text-sm font-medium text-gray-800">{emp.name}</div>
                            <div className="text-xs text-gray-500">
                              ID: {emp.employee_id || emp.employee_code}
                            </div>
                          </div>
                          <ChevronRightIcon className="h-4 w-4 text-gray-400" aria-hidden="true" />
                        </div>
                      </button>
                    ))}
                  {allEmployees.filter(emp => {
                    const searchTerm = employeeSearchTerm.toLowerCase().trim();
                    return (emp.name || '').toLowerCase().includes(searchTerm) ||
                           String(emp.employee_id || '').toLowerCase().includes(searchTerm) ||
                           String(emp.employee_code || '').toLowerCase().includes(searchTerm);
                  }).length === 0 && (
                    <div className="px-3 py-2 text-sm text-gray-500">No employees found</div>
                  )}
                </div>
              )}
            </div>

            <div className="flex flex-wrap items-center gap-2">
              {/* Date Search Button */}
              <button
                onClick={() => setShowDateSearch(!showDateSearch)}
                aria-expanded={showDateSearch}
                className={dateSearch.enabled ? BTN_SECONDARY_ACTIVE : BTN_SECONDARY}
              >
                <CalendarDaysIcon className="h-4 w-4" aria-hidden="true" />
                {dateSearch.enabled ? 'Date Filter Active' : 'Search by Date'}
              </button>

              <button
                onClick={openExportModal}
                className={BTN_PRIMARY}
              >
                <ArrowDownTrayIcon className="h-4 w-4" aria-hidden="true" />
                Export CSV
              </button>
            </div>
          </div>

          {/* Date Search Panel */}
          {showDateSearch && (
            <div className={`mb-6 p-5 ${CARD}`}>
              <div className="mb-4 flex items-center justify-between gap-4">
                <h3 className={SUBSECTION_TITLE}>
                  Search records by date range
                </h3>
                <button
                  onClick={() => setShowDateSearch(false)}
                  aria-label="Close date search"
                  className="-mr-1.5 flex h-8 w-8 items-center justify-center rounded-md text-gray-400 transition-colors duration-150 hover:bg-gray-100 hover:text-gray-800"
                >
                  <XMarkIcon className="h-5 w-5" aria-hidden="true" />
                </button>
              </div>

              <div className="grid grid-cols-1 items-end gap-4 md:grid-cols-2 lg:grid-cols-4">
                <div>
                  <label htmlFor="supervisor-date-start" className={LABEL}>
                    Start date
                  </label>
                  <input
                    id="supervisor-date-start"
                    type="date"
                    value={dateSearch.startDate}
                    onChange={(e) => setDateSearch(prev => ({ ...prev, startDate: e.target.value }))}
                    className={INPUT}
                  />
                </div>

                <div>
                  <label htmlFor="supervisor-date-end" className={LABEL}>
                    End date
                  </label>
                  <input
                    id="supervisor-date-end"
                    type="date"
                    value={dateSearch.endDate}
                    onChange={(e) => setDateSearch(prev => ({ ...prev, endDate: e.target.value }))}
                    className={INPUT}
                  />
                </div>

                <div className="flex gap-2">
                  <button
                    onClick={applyDateSearch}
                    disabled={!dateSearch.startDate && !dateSearch.endDate}
                    className={`${BTN_PRIMARY} flex-1`}
                  >
                    Apply
                  </button>
                </div>

                <div>
                  {dateSearch.enabled && (
                    <button
                      onClick={clearDateSearch}
                      className={`${BTN_SECONDARY} w-full`}
                    >
                      Clear filter
                    </button>
                  )}
                </div>
              </div>

              {dateSearch.enabled && (
                <div className="mt-4 flex items-center gap-2 rounded-md border border-gray-200 bg-gray-50 px-3 py-2 text-sm text-gray-700">
                  <InformationCircleIcon className="h-5 w-5 shrink-0 text-gray-400" aria-hidden="true" />
                  <div>
                    <strong className="font-medium text-gray-800">Active Date Filter:</strong>
                    {dateSearch.startDate && ` From ${new Date(dateSearch.startDate).toLocaleDateString()}`}
                    {dateSearch.endDate && ` To ${new Date(dateSearch.endDate).toLocaleDateString()}`}
                    {!dateSearch.startDate && !dateSearch.endDate && ' No date range specified'}
                  </div>
                </div>
              )}
            </div>
          )}

          {error && <div className={`mb-6 ${ALERT_ERROR}`} role="alert">{error}</div>}

          {activePage === 'CL' && (
            <SupervisorCL
              loading={loading}
              summary={filteredSummary}
              activeLabel={activeLabel}
              activeSection={activeSection}
              paginatedData={paginatedClData}
              currentPage={currentPage}
              setCurrentPage={setCurrentPage}
              itemsPerPage={itemsPerPage}
              setItemsPerPage={setItemsPerPage}
              totalItems={totalItems}
              handleDeleteCL={handleDeleteCL}
              goTo={goTo}
            />
          )}

          {activePage === 'IDP' && (
            <SupervisorIDP
              idpSummary={filteredIdpSummary}
              idpEmployees={filteredIdpEmployees}
              idpByStatus={filteredIdpByStatus}
              activeIDPSection={activeIDPSection}
              setActiveIDPSection={setActiveIDPSection}
              IDP_STATUS_SECTIONS={IDP_STATUS_SECTIONS}
              refreshIDPs={loadDashboard}
            />
          )}
        </div>
      </main>

      {/* RIGHT SIDEBAR */}
      <aside className={RIGHT_PANEL}>
        <div className="flex min-h-0 flex-col" style={{ height: '50%' }}>
          <div className="border-b border-gray-200 px-4 pb-3 pt-4">
            <PanelHeader
              icon={BellIcon}
              title="Notifications"
              count={unreadCount}
              highlight
              onExpand={() => setShowFullNotifications(true)}
            />
            {/* Filter controls for Notifications */}
            <div className="flex items-center justify-between gap-2">
              <FilterTabs value={notificationFilter} onChange={setNotificationFilter} />
              {unreadCount > 0 && (
                <button onClick={handleMarkAllAsRead} className={BTN_LINK}>
                  Mark all as read ({unreadCount})
                </button>
              )}
            </div>
          </div>

          <div className="no-scrollbar flex-1 space-y-0.5 overflow-y-auto p-2">
            {notifications.length === 0 ? (
              <p className="px-2 py-6 text-center text-sm text-gray-500">No notifications.</p>
            ) : (
              notifications.map((n, idx) => {
                const isUnread = String(n.status || '').toLowerCase() === 'unread';
                return (
                  <button
                    key={`${n.id}-${idx}`}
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

        <div className="border-t border-gray-200" />

        <div className="flex min-h-0 flex-col" style={{ height: '50%' }}>
          <div className="border-b border-gray-200 px-4 pb-3 pt-4">
            <PanelHeader
              icon={ClockIcon}
              title="Recent Actions"
              count={recentActions.length}
              onExpand={() => setShowFullRecentActions(true)}
            />
            {/* Filter controls for Recent Actions */}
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
                    <tr
                      key={`${a.id}-${idx}`}
                      className="border-t border-gray-100 first:border-t-0"
                    >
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

      <Modal
        open={modalState.open}
        title={modalState.title}
        message={modalState.message}
        showCancel={modalState.showCancel}
        confirmText={modalState.confirmText}
        cancelText={modalState.cancelText}
        onConfirm={handleModalConfirm}
        onClose={closeModal}
      />

      <NotificationModal
        open={notificationModalState.open}
        notification={notificationModalState.notification}
        onProceed={proceedToNotificationLink}
        onClose={closeNotificationModal}
      />

      <ProfileModal
        open={profileModalOpen}
        user={user}
        department={department}
        position={position}
        onClose={() => setProfileModalOpen(false)}
      />

      {/* IDP Creation Modal removed. All IDP creation is now handled in CreateIDPPage.jsx */}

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
        onClose={() => setShowFullNotifications(false)}
      />

      {/* Export Modal */}
      <Dialog
        open={exportModal.open}
        title="Export Data"
        onDismiss={closeExportModal}
        size="md"
        bodyClassName="space-y-5 px-5 py-5"
        footer={
          <>
            <button
              onClick={closeExportModal}
              className={BTN_SECONDARY}
              disabled={exportModal.loading}
            >
              Cancel
            </button>
            <button
              onClick={handleExportCSV}
              className={BTN_PRIMARY}
              disabled={exportModal.loading || !exportModal.startDate || !exportModal.endDate}
              title={!exportModal.startDate || !exportModal.endDate ? 'Please select both start and end dates' : ''}
            >
              {exportModal.loading ? (
                <>
                  <Spinner />
                  Exporting...
                </>
              ) : (
                <>
                  <ArrowDownTrayIcon className="h-4 w-4" aria-hidden="true" />
                  Export CSV
                </>
              )}
            </button>
          </>
        }
      >
        <div>
          <label htmlFor="export-module" className={LABEL}>Module</label>
          <select
            id="export-module"
            value={exportModal.module}
            onChange={(e) => setExportModal(prev => ({ ...prev, module: e.target.value, selectedStatus: 'ALL' }))}
            className={SELECT}
          >
            <option value="CL">Competency Leveling (CL)</option>
            <option value="IDP">Individual Development Plan (IDP)</option>
          </select>
        </div>

        <div>
          <label htmlFor="export-employee" className={LABEL}>
            Employee
            <span className="ml-2 font-normal text-gray-500">(Filter by specific employee or all)</span>
          </label>
          <select
            id="export-employee"
            value={exportModal.employee || selectedEmployee}
            onChange={(e) => setExportModal(prev => ({ ...prev, employee: e.target.value }))}
            className={SELECT}
          >
            <option value="ALL">All Employees</option>
            {allEmployees.map(emp => (
              <option key={emp.id} value={emp.employee_id || emp.employee_code || emp.id}>
                {emp.name} ({emp.employee_id || emp.employee_code})
              </option>
            ))}
          </select>
        </div>

        <div className="grid grid-cols-2 gap-4">
          <div>
            <label htmlFor="export-start" className={LABEL}>Start date</label>
            <input
              id="export-start"
              type="date"
              value={exportModal.startDate}
              onChange={(e) => setExportModal(prev => ({ ...prev, startDate: e.target.value }))}
              className={INPUT}
              max={exportModal.endDate || new Date().toISOString().split('T')[0]}
            />
          </div>

          <div>
            <label htmlFor="export-end" className={LABEL}>End date</label>
            <input
              id="export-end"
              type="date"
              value={exportModal.endDate}
              onChange={(e) => setExportModal(prev => ({ ...prev, endDate: e.target.value }))}
              className={INPUT}
              min={exportModal.startDate}
              max={new Date().toISOString().split('T')[0]}
            />
          </div>
        </div>

        <div>
          <label htmlFor="export-status" className={LABEL}>Status filter</label>
          <select
            id="export-status"
            value={exportModal.selectedStatus}
            onChange={(e) => setExportModal(prev => ({ ...prev, selectedStatus: e.target.value }))}
            className={SELECT}
          >
            <option value="ALL">All Statuses</option>
            {exportModal.module === 'CL' ? (
              CL_STATUS_SECTIONS.map(section => (
                <option key={section.key} value={section.key}>{section.label}</option>
              ))
            ) : (
              IDP_STATUS_SECTIONS.map(section => (
                <option key={section.key} value={section.key}>{section.label}</option>
              ))
            )}
          </select>
        </div>
      </Dialog>
    </div>
  );
}

/* COMPONENTS */

function SummaryCard({ label, value, gradientClass }) {
  return <StatCard label={label} value={value} gradientClass={gradientClass} />;
}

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
              <Th>Status</Th>
              <Th>Final Score</Th>
              <Th>Submitted At</Th>
              <Th className="text-right">Actions</Th>
            </tr>
          </thead>

          <tbody className={TBODY}>
            {data.map((item, idx) => (
              <tr key={`${item.id}-${idx}`} className={TR}>
                <Td className="font-medium text-gray-800">{item.id}</Td>
                <Td>{item.employee_name}</Td>
                <Td>{item.employee_id || item.employee_code}</Td>
                <Td>{item.department_name}</Td>
                <Td>{item.position_title}</Td>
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
                     item.status === 'DRAFT' ? 'Draft - Not Submitted' :
                     item.status}
                  </span>
                </Td>
                <Td className="tabular-nums">{item.total_score != null ? item.total_score : '-'}</Td>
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

function Modal({
  open,
  title,
  message,
  showCancel,
  confirmText = 'OK',
  cancelText = 'Cancel',
  onConfirm,
  onClose,
}) {
  return (
    <Dialog
      open={open}
      title={title}
      footer={
        <>
          {showCancel && (
            <button type="button" onClick={onClose} className={BTN_SECONDARY}>
              {cancelText}
            </button>
          )}
          <button type="button" onClick={onConfirm} className={BTN_PRIMARY}>
            {confirmText}
          </button>
        </>
      }
    >
      <p className="whitespace-pre-line text-sm text-gray-700">{message}</p>
    </Dialog>
  );
}

function NotificationModal({ open, notification, onProceed, onClose }) {
  const [canProceed, setCanProceed] = useState(true);

  useEffect(() => {
    if (!open || !notification) return;

    // Default to showing the button; but if this notification points to a supervisor review URL,
    // fetch the current header and hide the button when supervisor action is no longer required.
    async function checkIfActionNeeded() {
      try {
        const url = notification.url || '';
        const msg = String(notification.message || '').toLowerCase();
        // quick message-based heuristics: if it's acknowledged or explicitly for HR, don't show the button
        if (msg.includes('acknowledg') || msg.includes('acknowledged') || msg.includes('requires completion per hr')) {
          setCanProceed(false);
          return;
        }

        if (url.includes('/cl/supervisor/review/')) {
          const clean = String(url).split('?')[0].split('#')[0];
          const parts = clean.split('/').filter(Boolean);
          const id = parts[parts.length - 1];
          console.debug('[NotificationModal] CL url:', url, 'clean id:', id);
          if (!id) { setCanProceed(true); return; }
          const data = await apiRequest(`/api/cl/${id}`);
          // data.status exists and should indicate current status
          const status = (data && data.status) ? String(data.status).toUpperCase() : '';
          console.debug('[NotificationModal] CL status for', id, status);
          // Supervisor action required when status is PENDING_SUPERVISOR or RETURNED
          setCanProceed(['PENDING_SUPERVISOR', 'RETURNED'].includes(status));
        } else if (url.includes('/idp/supervisor/review/')) {
          const clean = String(url).split('?')[0].split('#')[0];
          const parts = clean.split('/').filter(Boolean);
          const id = parts[parts.length - 1];
          console.debug('[NotificationModal] IDP url:', url, 'clean id:', id);
          if (!id) { setCanProceed(true); return; }
          const res = await apiRequest(`/api/idp/${id}`);
          const status = (res && res.header && res.header.status) ? String(res.header.status).toUpperCase() : '';
          console.debug('[NotificationModal] IDP status for', id, status);
          setCanProceed(['PENDING_SUPERVISOR', 'RETURNED'].includes(status));
        } else {
          // For non-review links, keep the button visible
          setCanProceed(true);
        }
      } catch (err) {
        // If check fails (network/auth), hide the button to avoid showing actions that may no longer be needed.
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
          <button type="button" onClick={onClose} className={BTN_SECONDARY}>
            Close
          </button>
          {canProceed && (
            <button
              type="button"
              onClick={() => onProceed && onProceed(notification)}
              className={BTN_PRIMARY}
            >
              Go to Form
            </button>
          )}
        </>
      }
    >
      <dl className="space-y-4 text-sm">
        <div>
          <dt className={LABEL}>Message</dt>
          <dd className="text-gray-800">
            {notification.message || notification.title || 'No message'}
          </dd>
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
            <dd className="text-gray-800">
              {new Date(notification.created_at).toLocaleString()}
            </dd>
          </div>
        )}
        <div>
          <dt className={LABEL}>Status</dt>
          <dd>
            <span className={isUnread ? BADGE_TONES.info : BADGE}>
              {notification.status || 'Unknown'}
            </span>
          </dd>
        </div>
      </dl>
    </Dialog>
  );
}

function ProfileModal({ open, user, department, position, onClose }) {
  const [currentPassword, setCurrentPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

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
    ['Department', department?.name || user.department_name || user.department || '-'],
    ['Position', position?.title || user.position_title || user.position || '-'],
    ['Role', user.role],
  ];

  return (
    <Dialog
      open
      title="Profile"
      onDismiss={onClose}
      size="md"
      bodyClassName="p-0"
      headerExtra={<p className="text-sm text-gray-500">Supervisor information</p>}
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
          <h4 className="mb-3 text-sm font-semibold text-gray-800">Change Password</h4>
          {error && <div className={`mb-4 ${ALERT_ERROR}`} role="alert">{error}</div>}
          {success && <div className={`mb-4 ${ALERT_SUCCESS}`} role="status">{success}</div>}

          <div className="space-y-3">
            <div>
              <label htmlFor="sup-pw-current" className={LABEL}>Current password</label>
              <input
                id="sup-pw-current"
                type="password"
                autoComplete="current-password"
                placeholder="Current password"
                value={currentPassword}
                onChange={(e) => setCurrentPassword(e.target.value)}
                className={INPUT}
              />
            </div>
            <div>
              <label htmlFor="sup-pw-new" className={LABEL}>New password</label>
              <input
                id="sup-pw-new"
                type="password"
                autoComplete="new-password"
                placeholder="New password"
                value={newPassword}
                onChange={(e) => setNewPassword(e.target.value)}
                className={INPUT}
              />
            </div>
            <div>
              <label htmlFor="sup-pw-confirm" className={LABEL}>Confirm new password</label>
              <input
                id="sup-pw-confirm"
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
              {loading ? 'Saving...' : 'Change Password'}
            </button>
          </div>
        </form>
      </section>
    </Dialog>
  );
}

function FullRecentActionsModal({ open, recentActions, onActionClick, onClose }) {
  const [dateFilter, setDateFilter] = useState({ startDate: '', endDate: '' });
  const [searchTerm, setSearchTerm] = useState('');
  const [page, setPage] = useState(1);
  const PAGE_SIZE = 10;

  // Filter actions by date range and search term (before any conditional logic)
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

    // Search term filtering (search in title, description)
    if (searchTerm.trim()) {
      const search = searchTerm.toLowerCase();
      const matchTitle = (a.title || '').toLowerCase().includes(search);
      const matchDescription = (a.description || '').toLowerCase().includes(search);
      if (!matchTitle && !matchDescription) return false;
    }

    return true;
  });

  // Auto-reset page when filters change using derived state
  const currentValidPage = useMemo(() => {
    const total = Math.max(1, Math.ceil(filteredActions.length / PAGE_SIZE));
    if (page > total) return total;
    if (page < 1) return 1;
    return page;
  }, [filteredActions, page]);

  // Update page state only when necessary to prevent infinite loops
  useEffect(() => {
    if (currentValidPage !== page) {
      const timer = setTimeout(() => setPage(currentValidPage), 0);
      return () => clearTimeout(timer);
    }
  }, [currentValidPage, page]);

  if (!open) return null;

  const visibleActions = filteredActions.slice((currentValidPage - 1) * PAGE_SIZE, currentValidPage * PAGE_SIZE);

  return (
    <Dialog open title="Recent Actions" onDismiss={onClose} size="xl" bodyClassName="p-0">
      {/* Date Filter */}
      <div className="grid grid-cols-1 gap-3 border-b border-gray-200 px-5 py-4 sm:grid-cols-[1fr_1fr_auto] sm:items-end">
        <div>
          <label htmlFor="sup-ra-start" className={LABEL}>Start date</label>
          <input
            id="sup-ra-start"
            type="date"
            value={dateFilter.startDate}
            onChange={(e) => setDateFilter({ ...dateFilter, startDate: e.target.value })}
            className={INPUT}
          />
        </div>
        <div>
          <label htmlFor="sup-ra-end" className={LABEL}>End date</label>
          <input
            id="sup-ra-end"
            type="date"
            value={dateFilter.endDate}
            onChange={(e) => setDateFilter({ ...dateFilter, endDate: e.target.value })}
            className={INPUT}
          />
        </div>
        <button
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
          <label htmlFor="sup-ra-search" className={LABEL}>Search employee name</label>
          <input
            id="sup-ra-search"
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
                  {visibleActions.map((a, idx) => (
                    <tr
                      key={`${a.id}-${idx}`}
                      className={TR}
                    >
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
            <div className="flex items-center justify-between border-t border-gray-200 px-4 py-3">
              <span className="text-xs text-gray-500">
                Page {page} of {Math.max(1, Math.ceil(filteredActions.length / PAGE_SIZE))}
              </span>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => setPage((p) => Math.max(1, p - 1))}
                  disabled={page <= 1}
                  className={BTN_ROW}
                >
                  Prev
                </button>
                <button
                  type="button"
                  onClick={() => setPage((p) => {
                    const total = Math.max(1, Math.ceil(filteredActions.length / PAGE_SIZE));
                    return Math.min(total, p + 1);
                  })}
                  disabled={page >= Math.max(1, Math.ceil(filteredActions.length / PAGE_SIZE))}
                  className={BTN_ROW}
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

function FullNotificationsModal({ open, notifications, onNotificationClick, onClose }) {
  if (!open) return null;

  return (
    <Dialog open title="All Notifications" onDismiss={onClose} size="xl" bodyClassName="p-2">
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
                    <p className={isUnread ? 'font-medium' : ''}>
                      {n.message || n.title || 'Notification'}
                    </p>
                    <p className="mt-1 flex flex-wrap items-center gap-2 text-xs text-gray-500">
                      {n.module && <span>Module: {n.module}</span>}
                      {n.created_at && (
                        <span>{new Date(n.created_at).toLocaleString()}</span>
                      )}
                    </p>
                  </div>
                  {isUnread && (
                    <span className={BADGE_TONES.info}>
                      Unread
                    </span>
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

export default SupervisorDashboard;
