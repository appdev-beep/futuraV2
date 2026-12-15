// src/pages/HR/HRDashboard.jsx
import { useEffect, useState, useMemo } from 'react';
import React from 'react';
import { useNavigate, useLocation } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext';
import { apiRequest } from '../../api/client';
import { RoleSwitcher } from '../../components';
import {
  BellIcon,
  ArrowRightOnRectangleIcon,
  ClipboardDocumentCheckIcon,
  CheckCircleIcon,
  Squares2X2Icon,
  ClockIcon,
  UserIcon,
  BriefcaseIcon,
  PencilSquareIcon,
  UsersIcon,
  BookOpenIcon,
  ChevronDownIcon,
  ChevronRightIcon,
  ExclamationTriangleIcon,
  CalendarDaysIcon,
  ArrowDownTrayIcon,
  ArrowUturnLeftIcon,
  InformationCircleIcon,
  XMarkIcon,
} from '@heroicons/react/24/outline';
import '../../index.css';
import '../../App.css';
import ProficiencyTable from '../../components/ProficiencyGuide';
import { displayStatus } from '../../utils/statusHelper';
import { COMPLETION_STATUS_OPTIONS } from '../Shared/idpConstants';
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
  BTN_LINK,
  BTN_PRIMARY,
  BTN_ROW,
  BTN_SECONDARY,
  CARD,
  INPUT,
  LABEL,
  LOGOUT_BUTTON_BLUE,
  RIGHT_PANEL,
  SELECT,
  TABLE,
  TABLE_WRAP,
  TBODY,
  THEAD,
  TR,
  navItemClass,
  notificationItemClass,
  statusBadgeClass,
} from '../../components/dashboardStyles';

// Sidebar sub-items (status sections). The module button above
// them carries the blue active state; the selected section gets a neutral highlight.
const SIDEBAR_FOCUS = 'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white';

function sidebarSubItemClass(active) {
  return (
    `flex w-full items-center justify-between gap-2 rounded-md px-3 py-2 text-left text-xs font-medium transition-colors duration-150 ${SIDEBAR_FOCUS} ` +
    (active ? 'bg-blue-700 text-white' : 'text-blue-100 hover:bg-blue-800 hover:text-white')
  );
}

const SIDEBAR_COUNT = 'rounded bg-blue-700 px-1.5 py-px text-[11px] font-semibold tabular-nums text-white';
const SIDEBAR_HEADING = 'mb-1 mt-3 px-3 text-[11px] font-semibold uppercase tracking-wide text-blue-200';

// Compact rows-per-page select for the pagination bars.
const PAGE_SIZE_SELECT =
  'h-8 rounded-md border border-gray-300 bg-white pl-2 pr-8 text-sm text-gray-800 transition-colors duration-150 ' +
  'hover:border-gray-400 focus:border-blue-600 focus:outline-none focus:ring-3 focus:ring-blue-600/15';
const PAGINATION_BAR = 'mt-4 flex flex-wrap items-center justify-between gap-3 rounded-lg border border-gray-200 bg-white px-4 py-3';

function HRDashboard() {
  // Initialize user from localStorage
  const storedUser = localStorage.getItem('user');
  const initialUser = storedUser ? JSON.parse(storedUser) : null;
  const [user] = useState(initialUser);
  const navigate = useNavigate();
  const location = useLocation();
  const { logout } = useAuth();
  
  useEffect(() => {
    if (!user) {
      window.location.assign('/login');
    } else {
      const myRoles = Array.isArray(user.roles) && user.roles.length ? user.roles : [user.role];
      if (!myRoles.includes('HR')) {
        window.location.assign('/');
      }
    }
  }, [user]);

  // Do not return early; handle redirect in JSX below
  // Removed unused loading and error state
  
  const [summary, setSummary] = useState({
    clPending: 0,
    clApproved: 0,
    clReturned: 0,
  });

  // Removed unused clByStatus state
  const [allIncomingCL, setAllIncomingCL] = useState([]);
    // Fetch all incoming CLs for HR on mount
    useEffect(() => {
      async function fetchIncomingCLs() {
        try {
          const data = await apiRequest('/api/cl/hr/incoming', { method: 'GET' });
          setAllIncomingCL(data || []);
        } catch (err) {
          console.error('Failed to load incoming CLs', err);
        }
      }
      fetchIncomingCLs();
    }, []);
  const [allDepartments, setAllDepartments] = useState([]);
    // Fetch departments on mount (restore if removed)
    useEffect(() => {
      async function fetchDepartments() {
        try {
          const deps = await apiRequest('/api/lookup/departments', { method: 'GET' });
          console.log('Fetched departments:', deps);
          setAllDepartments(deps || []);
        } catch (err) {
          console.error('Failed to load departments', err);
        }
      }
      fetchDepartments();
    }, []);
  const [notifications, setNotifications] = useState([]);
  const [recentActions, setRecentActions] = useState([]);
  const [notificationFilter, setNotificationFilter] = useState('ALL');
  const [recentActionFilter, setRecentActionFilter] = useState('ALL');

  const [activeSection, setActiveSection] = useState('ALL');
  const [activeModule, setActiveModule] = useState('CL'); // 'CL' or 'IDP'
  const [activeIDPSection, setActiveIDPSection] = useState('ALL');
  const [selectedDepartment, setSelectedDepartment] = useState('ALL');
  const [departmentSearch, setDepartmentSearch] = useState('');
  const [isDepartmentSearchFocused, setIsDepartmentSearchFocused] = useState(false);
  const [showFullRecentActions, setShowFullRecentActions] = useState(false);
  const [showFullNotifications, setShowFullNotifications] = useState(false);
  const [showClAction, setShowClAction] = useState(false);
  const [showClInReview, setShowClInReview] = useState(false);
  const [showIdpAction, setShowIdpAction] = useState(false);
  const [showIdpInReview, setShowIdpInReview] = useState(false);
  const [navOpen, setNavOpen] = useState(false); // mobile/tablet nav drawer

  // Date search state
  const [dateSearch, setDateSearch] = useState({
    startDate: '',
    endDate: '',
    enabled: false
  });
  const [showDateSearch, setShowDateSearch] = useState(false);
  const [recentActionsPagination, setRecentActionsPagination] = useState({
    currentPage: 1,
    itemsPerPage: 10
  });
  const [clPagination, setClPagination] = useState({
    currentPage: 1,
    itemsPerPage: 10
  });
  const [idpPagination, setIdpPagination] = useState({
    currentPage: 1,
    itemsPerPage: 10
  });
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
  const [department, setDepartment] = useState(null);
  const [position, setPosition] = useState(null);

  useEffect(() => {
    if (!user) return;
    async function fetchDeptPos() {
      try {
        const departments = await apiRequest('/api/lookup/departments', { method: 'GET' });
        const dept = (departments || []).find(d => d.id === user.department_id);
        setDepartment(dept || null);
      } catch {
        setDepartment(null);
      }

      try {
        const positions = await apiRequest('/api/lookup/positions', { method: 'GET' });
        const pos = (positions || []).find(p => p.id === user.position_id);
        setPosition(pos || null);
      } catch {
        setPosition(null);
      }
    }

    fetchDeptPos();
  }, [user]);

  const [clDetailsModal, setClDetailsModal] = useState({
    open: false,
    clId: null,
    details: null,
    loading: false,
  });
  const [exportModal, setExportModal] = useState({
    open: false,
    loading: false,
    startDate: '',
    endDate: '',
    module: 'CL',
    selectedStatus: 'ALL',
    department: 'ALL'
  });
  const [allIncomingIDP, setAllIncomingIDP] = useState([]);
  const [idpLoading, setIdpLoading] = useState(false);
  const [idpError, setIdpError] = useState(null);

  // Dynamically build CL status sections based on selected department's has_am
  const CL_STATUS_SECTIONS = useMemo(() => {
    const sections = [
      { key: 'DRAFT', label: 'Returned for Review', icon: PencilSquareIcon },
      { key: 'PENDING_EMPLOYEE', label: 'For Approval by Employee', icon: UserIcon },
      { key: 'PENDING_HR', label: 'For Approval by HR', icon: BriefcaseIcon },
    ];
    // Find the selected department object
    const deptObj = allDepartments.find(d => d.name === selectedDepartment);
    if (deptObj && deptObj.has_am) {
      sections.push({ key: 'PENDING_AM', label: 'For Approval by Assistant Manager', icon: ClockIcon });
    }
    sections.push({ key: 'PENDING_MANAGER', label: 'For Approval by Manager', icon: ClockIcon });
    sections.push({ key: 'APPROVED', label: 'Approved', icon: CheckCircleIcon });
    return sections;
  }, [allDepartments, selectedDepartment]);

  const IDP_STATUS_SECTIONS = useMemo(() => {
    const sections = [
      { key: 'DRAFT', label: 'Returned for Review', icon: PencilSquareIcon },
      { key: 'PENDING_EMPLOYEE', label: 'For Approval by Employee', icon: UserIcon },
      { key: 'PENDING_HR', label: 'For Approval by HR', icon: BriefcaseIcon },
    ];
    const deptObj = allDepartments.find(d => d.name === selectedDepartment);
    if (deptObj && deptObj.has_am) {
      sections.push({ key: 'PENDING_AM', label: 'For Approval by Assistant Manager', icon: ClockIcon });
    }
    sections.push({ key: 'PENDING_MANAGER', label: 'For Approval by Manager', icon: ClockIcon });
    sections.push({ key: 'FOR_COMPLETION', label: 'For Completion', icon: ClockIcon });
    sections.push({ key: 'CYCLE_COMPLETED', label: 'Cycle Completed', icon: CheckCircleIcon });
    return sections;
  }, [allDepartments, selectedDepartment]);

  // Auth check – must be logged in and HR is handled in useEffect above. No early returns here.

  // Load dashboard
  // Removed unused loadDashboard function and effect

  // Notifications (polling)
  useEffect(() => {
    if (!user) return;

    let timer;

    async function loadNotifications() {
      try {
        const data = await apiRequest('/api/notifications');
        setNotifications(data || []);
      } catch (err) {
        console.error('Failed to load notifications', err);
      }
    }

    loadNotifications();
    timer = setInterval(loadNotifications, 15000);

    return () => clearInterval(timer);
  }, [user]);

  // Recent actions
  useEffect(() => {
    if (!user) return;

    async function loadRecentActions() {
      try {
        const data = await apiRequest('/api/recent-actions');
        setRecentActions(data || []);
      } catch (err) {
        console.error('Failed to load recent actions', err);
      }
    }

    loadRecentActions();
  }, [user, CL_STATUS_SECTIONS]);

  // Reset CL pagination when filters change
  useEffect(() => {
    setClPagination(prev => ({ ...prev, currentPage: 1 }));
  }, [activeSection, selectedDepartment, activeModule, dateSearch]);

  // Reset IDP pagination when filters change
  useEffect(() => {
    setIdpPagination(prev => ({ ...prev, currentPage: 1 }));
  }, [activeIDPSection, selectedDepartment, activeModule, dateSearch]);

  function goTo(url) {
    const currentPath = window.location.pathname;
    const targetPath = url.split('?')[0];
    
    // If already on the target page, just reload data instead of full refresh
    if (currentPath === targetPath) {
      window.location.reload();
      return;
    }
    
    window.location.href = url;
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

  function handleLogout() {
  openModal({
    title: 'Confirm Logout',
    message: 'Are you sure you want to logout?',
    showCancel: true,
    confirmText: 'Logout',
    cancelText: 'Cancel',
    onConfirm: () => logout(navigate),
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
    const url = action.url || '/hr';
    const currentPath = window.location.pathname;
    const targetPath = url.split('?')[0];
    
    if (currentPath === targetPath) {
      // Just close modal and stay on current page
      return;
    }
    
    // Navigate to different page
    const separator = url.includes('?') ? '&' : '?';
    window.location.assign(`${url}${separator}viewOnly=true`);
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
    const url = n?.url || '/hr';
    const currentPath = window.location.pathname;
    const targetPath = url.split('?')[0];
    
    if (currentPath === targetPath) {
      // Stay on current page without refresh
      return;
    }
    
    // Navigate to different page
    window.location.href = url;
  }

  function closeNotificationModal() {
    setNotificationModalState({ open: false, notification: null });
  }

  async function handleCLClick(clId) {
    try {
      setClDetailsModal({
        open: true,
        clId,
        details: null,
        loading: true,
      });

      const data = await apiRequest(`/api/cl/${clId}`, { method: 'GET' });
      
      setClDetailsModal(prev => ({
        ...prev,
        details: data,
        loading: false,
      }));
    } catch (err) {
      console.error('Failed to load CL details:', err);
      setClDetailsModal(prev => ({
        ...prev,
        loading: false,
      }));
    }
  }

  function closeCLDetailsModal() {
    setClDetailsModal({
      open: false,
      clId: null,
      details: null,
      loading: false,
    });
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
      module: activeModule,
      selectedStatus: 'ALL',
      department: selectedDepartment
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
      department: 'ALL'
    });
  }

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

  async function handleExportCSV() {
    const { startDate, endDate, module, selectedStatus, department } = exportModal;
    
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
        endDate,
        department: department === 'ALL' ? 'ALL' : department,
        status: selectedStatus
      });
      
      const endpoint = module === 'CL' ? '/api/cl/hr/export' : '/api/idp/hr/export';
      const response = await fetch(`${import.meta.env.VITE_API_BASE_URL}${endpoint}?${queryParams}`, {
        headers: {
          'Authorization': `Bearer ${localStorage.getItem('token')}`
        }
      });
      
      if (!response.ok) {
        // Try to parse JSON error, but if response is HTML, show a generic message
        let errorMessage = 'Export failed';
        try {
          const error = await response.json();
          errorMessage = error.message || 'Export failed';
        } catch {
          // Response was not JSON (likely HTML error page)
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
      a.download = `${module}_Export_${department === 'ALL' ? 'All' : department}_${startDate}_${endDate}.csv`;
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

  const unreadCount = useMemo(() => {
    return (notifications || []).filter(
      (n) => String(n.status || '').toLowerCase() === 'unread'
    ).length;
  }, [notifications]);

  const filteredNotifications = useMemo(() => {
    if (notificationFilter === 'ALL') return notifications;
    return notifications.filter(n => n.module === notificationFilter);
  }, [notifications, notificationFilter]);

  const filteredRecentActions = useMemo(() => {
    if (recentActionFilter === 'ALL') return recentActions;
    return recentActions.filter(a => a.module === recentActionFilter);
  }, [recentActions, recentActionFilter]);

  // Paginated recent actions for sidebar
  const paginatedRecentActions = useMemo(() => {
    const { currentPage, itemsPerPage } = recentActionsPagination;
    const startIndex = (currentPage - 1) * itemsPerPage;
    const endIndex = startIndex + itemsPerPage;
    return filteredRecentActions.slice(startIndex, endIndex);
  }, [filteredRecentActions, recentActionsPagination]);

  const totalRecentActionPages = Math.ceil(filteredRecentActions.length / recentActionsPagination.itemsPerPage);

  // Get unique departments from incoming CLs
  const departments = useMemo(() => {
    if (!allDepartments || allDepartments.length === 0) {
      console.log('No allDepartments available:', allDepartments);
      return [];
    }
    const result = allDepartments.map(d => d.name).sort();
    console.log('Computed departments:', result);
    return result;
  }, [allDepartments]);

  const filteredDepartments = useMemo(() => {
    if (!departmentSearch.trim()) return departments;
    const term = departmentSearch.toLowerCase();
    return departments.filter(d => d.toLowerCase().includes(term));
  }, [departments, departmentSearch]);

  // Set first department as default when departments load
  // Default is 'ALL' (explicit) so we don't auto-select the first department

  // Load department-specific summary when department changes
  useEffect(() => {
    async function loadSummary() {
      try {
        const endpoint = selectedDepartment === 'ALL'
          ? '/api/cl/hr/summary'
          : `/api/cl/hr/summary?department=${encodeURIComponent(selectedDepartment)}`;
        const data = await apiRequest(endpoint);
        setSummary({
          clPending: data.pending || 0,
          clApproved: data.approved || 0,
          clReturned: data.returned || 0,
        });
      } catch (err) {
        console.error('Failed to load summary:', err);
      }
    }
    if (user) loadSummary();
  }, [user, selectedDepartment, location.search]);

  // Load incoming IDPs for HR (load all once so dropdown can show counts for both CL and IDP)
  useEffect(() => {
    async function loadIncomingIDPs() {
      setIdpLoading(true);
      try {
        const data = await apiRequest('/api/idp/hr/incoming');
        setAllIncomingIDP(data || []);
      } catch (err) {
        console.error('Failed to load IDPs', err);
        setIdpError(`Error loading IDPs: ${err.message || 'Unknown error'}`);
      } finally {
        setIdpLoading(false);
      }
    }
    if (user) loadIncomingIDPs();
  }, [user]);

  // Fetch filtered IDPs when switching to IDP module or department changes
  useEffect(() => {
    async function fetchIDPs() {
      if (activeModule !== 'IDP') return;
      setIdpLoading(true);
      setIdpError(null);
      try {
        const endpoint = selectedDepartment === 'ALL'
          ? '/api/idp/hr/incoming'
          : `/api/idp/hr/incoming?department=${encodeURIComponent(selectedDepartment)}`;
        const data = await apiRequest(endpoint);
        setAllIncomingIDP(data || []);
      } catch (err) {
        console.error('Failed to fetch IDPs:', err);
        setIdpError(err.message || 'Failed to load IDPs');
      } finally {
        setIdpLoading(false);
      }
    }
    if (user) fetchIDPs();
  }, [user, selectedDepartment, activeModule]);

  const sectionCounts = useMemo(() => {
    if (!allIncomingCL) return { ALL: 0 };
    const filtered = selectedDepartment === 'ALL' ? allIncomingCL : allIncomingCL.filter(cl => cl.department_name === selectedDepartment);
    const counts = { ALL: filtered.length };
    CL_STATUS_SECTIONS.forEach(({ key }) => {
      counts[key] = filtered.filter(cl => cl.status === key).length;
    });
    return counts;
  }, [allIncomingCL, selectedDepartment, CL_STATUS_SECTIONS]);

  // Grouped counts for CL
  const clActionRequiredCount = useMemo(() => {
    return ['DRAFT', 'RETURNED', 'PENDING_HR'].reduce((sum, status) => sum + (sectionCounts[status] || 0), 0);
  }, [sectionCounts]);

  const clInReviewCount = useMemo(() => {
    return ['PENDING_SUPERVISOR', 'PENDING_MANAGER', 'PENDING_AM', 'PENDING_EMPLOYEE'].reduce((sum, status) => sum + (sectionCounts[status] || 0), 0);
  }, [sectionCounts]);

  // Grouped counts for IDP
  const idpActionRequiredCount = useMemo(() => {
    const filteredIDPs = selectedDepartment === 'ALL' ? allIncomingIDP : allIncomingIDP.filter(idp => idp.department_name === selectedDepartment);
    return ['DRAFT', 'RETURNED', 'FOR_COMPLETION', 'PENDING_HR'].reduce((sum, status) => {
      return sum + filteredIDPs.filter(idp => idp.status === status).length;
    }, 0);
  }, [allIncomingIDP, selectedDepartment]);

  const idpInReviewCount = useMemo(() => {
    const filteredIDPs = selectedDepartment === 'ALL' ? allIncomingIDP : allIncomingIDP.filter(idp => idp.department_name === selectedDepartment);
    return ['PENDING_MANAGER', 'PENDING_AM', 'PENDING_EMPLOYEE'].reduce((sum, status) => {
      return sum + filteredIDPs.filter(idp => idp.status === status).length;
    }, 0);
  }, [allIncomingIDP, selectedDepartment]);

  const activeLabel = useMemo(() => {
    if (activeModule === 'CL') {
      if (activeSection === 'ALL') return 'All Competency Levelings';
      const s = CL_STATUS_SECTIONS.find(sec => sec.key === activeSection);
      return s ? s.label : 'All Competency Levelings';
    } else {
      if (activeIDPSection === 'ALL') return 'All IDP Levelings';
      const s = IDP_STATUS_SECTIONS.find(sec => sec.key === activeIDPSection);
      return s ? s.label : 'All IDP Levelings';
    }
  }, [activeModule, activeSection, CL_STATUS_SECTIONS, activeIDPSection, IDP_STATUS_SECTIONS]);

  const filteredIncomingIDPs = useMemo(() => {
    let filtered = !selectedDepartment || selectedDepartment === 'ALL' ? allIncomingIDP : allIncomingIDP.filter(idp => idp.department_name === selectedDepartment);
    
    // Apply date filtering if enabled
    if (dateSearch.enabled && (dateSearch.startDate || dateSearch.endDate)) {
      filtered = filtered.filter(item => {
        const itemDate = new Date(item.created_at || item.submitted_at);
        const startDate = dateSearch.startDate ? new Date(dateSearch.startDate) : null;
        const endDate = dateSearch.endDate ? new Date(dateSearch.endDate + 'T23:59:59') : null;
        
        if (startDate && itemDate < startDate) return false;
        if (endDate && itemDate > endDate) return false;
        return true;
      });
    }
    
    return filtered;
  }, [allIncomingIDP, selectedDepartment, dateSearch]);

  // Filter incoming CLs by selected department and date range
  const filteredIncomingCLs = useMemo(() => {
    let filtered = !selectedDepartment || selectedDepartment === 'ALL' ? allIncomingCL : allIncomingCL.filter(cl => cl.department_name === selectedDepartment);
    
    // Apply date filtering if enabled
    if (dateSearch.enabled && (dateSearch.startDate || dateSearch.endDate)) {
      filtered = filtered.filter(item => {
        const itemDate = new Date(item.created_at || item.submitted_at);
        const startDate = dateSearch.startDate ? new Date(dateSearch.startDate) : null;
        const endDate = dateSearch.endDate ? new Date(dateSearch.endDate + 'T23:59:59') : null;
        
        if (startDate && itemDate < startDate) return false;
        if (endDate && itemDate > endDate) return false;
        return true;
      });
    }
    
    return filtered;
  }, [allIncomingCL, selectedDepartment, dateSearch]);

  // Total pages calculation
  const totalCLPages = Math.ceil(filteredIncomingCLs.length / clPagination.itemsPerPage);

  // Total pages calculation for IDP
  const totalIDPPages = Math.ceil(filteredIncomingIDPs.length / idpPagination.itemsPerPage);

  // Helper function to get paginated data for a specific CL status
  const getPaginatedCLByStatus = (status) => {
    const items = filteredIncomingCLs.filter(cl => cl.status === status);
    const { currentPage, itemsPerPage } = clPagination;
    const startIndex = (currentPage - 1) * itemsPerPage;
    return items.slice(startIndex, startIndex + itemsPerPage);
  };

  // Helper function to get paginated data for a specific IDP status
  const getPaginatedIDPByStatus = (status) => {
    const items = filteredIncomingIDPs.filter(idp => idp.status === status);
    const { currentPage, itemsPerPage } = idpPagination;
    const startIndex = (currentPage - 1) * itemsPerPage;
    return items.slice(startIndex, startIndex + itemsPerPage);
  };

  if (!user) {
    return null;
  }

  return (
    <div className="flex h-screen bg-white text-gray-800">
      {/* LEFT SIDEBAR */}
      <SidebarShell
        tone="blue" open={navOpen} onClose={() => setNavOpen(false)} label="HR navigation">
        <SidebarBrand tone="blue" subtitle="HR Portal" onClose={() => setNavOpen(false)} />

        <div className="no-scrollbar flex min-h-0 flex-1 flex-col overflow-y-auto">
          {/* Department filter */}
          <div className="border-b border-blue-800 px-3 py-4">
            <label htmlFor="hr-dept-search" className="mb-1.5 block px-1 text-xs font-medium text-blue-200">
              Filter by department
            </label>
            <div>
              <input
                id="hr-dept-search"
                type="text"
                value={departmentSearch}
                onChange={(e) => setDepartmentSearch(e.target.value)}
                onFocus={() => setIsDepartmentSearchFocused(true)}
                onBlur={() => setTimeout(() => setIsDepartmentSearchFocused(false), 150)}
                placeholder="Search departments…"
                className="block h-9 w-full rounded-md border border-blue-700 bg-blue-800 px-3 text-sm text-white placeholder:text-blue-300 transition-colors duration-150 focus:border-blue-400 focus:outline-none focus:ring-3 focus:ring-blue-400/40"
              />

              {/* Show dropdown when focused or when typing */}
              {(isDepartmentSearchFocused || departmentSearch) && (
                <div className="no-scrollbar mt-1 max-h-40 overflow-y-auto rounded-md border border-blue-600 bg-blue-700 py-1">
                  <div
                    className={`cursor-pointer px-3 py-1.5 text-xs transition-colors duration-150 hover:bg-blue-600 hover:text-white ${selectedDepartment === 'ALL' ? 'bg-blue-600 text-white' : 'text-blue-100'}`}
                    onMouseDown={(e) => e.preventDefault()}
                    onClick={() => {
                      setSelectedDepartment('ALL');
                      setDepartmentSearch('');
                      setIsDepartmentSearchFocused(false);
                    }}
                  >
                    <span>All Departments ({allIncomingCL.length} CLs, {allIncomingIDP.length} IDPs)</span>
                  </div>
                  {(departmentSearch ? filteredDepartments : departments).map(dept => {
                    const clCount = allIncomingCL.filter(item => item.department_name === dept).length;
                    const idpCount = allIncomingIDP.filter(item => item.department_name === dept).length;
                    return (
                      <div
                        key={dept}
                        className={`cursor-pointer px-3 py-1.5 text-xs transition-colors duration-150 hover:bg-blue-600 hover:text-white ${selectedDepartment === dept ? 'bg-blue-600 text-white' : 'text-blue-100'}`}
                        onMouseDown={(e) => e.preventDefault()}
                        onClick={() => {
                          setSelectedDepartment(dept);
                          setDepartmentSearch('');
                          setIsDepartmentSearchFocused(false);
                        }}
                      >
                        <span>{dept} ({clCount} CLs, {idpCount} IDPs)</span>
                      </div>
                    );
                  })}
                </div>
              )}

              {/* Show current selection when not searching and not focused */}
              {!departmentSearch && !isDepartmentSearchFocused && (
                <div className="mt-2 rounded-md border border-blue-800 px-3 py-2 text-xs text-blue-100">
                  <span className="text-blue-200">Current: </span>
                  {selectedDepartment === 'ALL' ?
                    `All Departments (${allIncomingCL.length} CLs, ${allIncomingIDP.length} IDPs)` :
                    `${selectedDepartment} (${allIncomingCL.filter(item => item.department_name === selectedDepartment).length} CLs, ${allIncomingIDP.filter(item => item.department_name === selectedDepartment).length} IDPs)`
                  }
                </div>
              )}
            </div>
          </div>

          <nav className="flex-1 space-y-5 p-3">
            {/* Employee Management (moved to header) */}

            {/* Competency Leveling */}
            <div>
              <button
                type="button"
                data-nav-item
                onClick={() => { setActiveModule('CL'); setActiveSection('ALL'); }}
                aria-current={activeModule === 'CL' ? 'page' : undefined}
                className={navItemClass(activeModule === 'CL', 'blue')}
              >
                <ClipboardDocumentCheckIcon className="h-5 w-5 shrink-0" aria-hidden="true" />
                <span className="whitespace-nowrap">Competency Leveling</span>
              </button>

              {/* CL Sections */}
              <p className={SIDEBAR_HEADING}>CL sections</p>

              <div className="space-y-0.5">
                <button
                  type="button"
                  data-nav-item
                  onClick={() => { setActiveModule('CL'); setActiveSection('ALL'); }}
                  className={sidebarSubItemClass(activeModule === 'CL' && activeSection === 'ALL')}
                >
                  <span className="flex items-center gap-2">
                    <Squares2X2Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    All
                  </span>
                  <span className={SIDEBAR_COUNT}>{sectionCounts.ALL || 0}</span>
                </button>

                {/* Grouped: Action Required */}
                <button
                  type="button"
                  onClick={() => setShowClAction((v) => !v)}
                  aria-expanded={showClAction}
                  className={sidebarSubItemClass(false)}
                >
                  <span className="flex items-center gap-2">
                    {(showClAction ? <ChevronDownIcon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />)}
                    <ExclamationTriangleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    Action Required
                  </span>
                  <span className={SIDEBAR_COUNT}>{clActionRequiredCount}</span>
                </button>
                {showClAction && (
                  <div className="ml-4 space-y-0.5 border-l border-blue-800 pl-2">
                    {CL_STATUS_SECTIONS.filter(s => ['DRAFT', 'RETURNED', 'PENDING_HR'].includes(s.key)).map(({ key, label, icon }) => {
                      const Icon = icon;
                      return (
                        <button
                          key={key}
                          type="button"
                          data-nav-item
                          onClick={() => { setActiveModule('CL'); setActiveSection(key); }}
                          className={sidebarSubItemClass(activeModule === 'CL' && activeSection === key)}
                        >
                          <span className="flex items-center gap-2">
                            <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                            {label}
                          </span>
                          <span className={SIDEBAR_COUNT}>{sectionCounts[key] || 0}</span>
                        </button>
                      );
                    })}
                  </div>
                )}

                {/* Grouped: In Review */}
                <button
                  type="button"
                  onClick={() => setShowClInReview((v) => !v)}
                  aria-expanded={showClInReview}
                  className={sidebarSubItemClass(false)}
                >
                  <span className="flex items-center gap-2">
                    {(showClInReview ? <ChevronDownIcon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />)}
                    <ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    In Review
                  </span>
                  <span className={SIDEBAR_COUNT}>{clInReviewCount}</span>
                </button>
                {showClInReview && (
                  <div className="ml-4 space-y-0.5 border-l border-blue-800 pl-2">
                    {CL_STATUS_SECTIONS.filter(s => ['PENDING_SUPERVISOR', 'PENDING_MANAGER', 'PENDING_AM', 'PENDING_EMPLOYEE'].includes(s.key)).map(({ key, label, icon }) => {
                      const Icon = icon;
                      return (
                        <button
                          key={key}
                          type="button"
                          data-nav-item
                          onClick={() => { setActiveModule('CL'); setActiveSection(key); }}
                          className={sidebarSubItemClass(activeModule === 'CL' && activeSection === key)}
                        >
                          <span className="flex items-center gap-2">
                            <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                            {label}
                          </span>
                          <span className={SIDEBAR_COUNT}>{sectionCounts[key] || 0}</span>
                        </button>
                      );
                    })}
                  </div>
                )}

                {/* Other individual status sections that don't fit in groups */}
                {CL_STATUS_SECTIONS.filter(s => !['DRAFT', 'RETURNED', 'PENDING_HR', 'PENDING_SUPERVISOR', 'PENDING_MANAGER', 'PENDING_AM', 'PENDING_EMPLOYEE'].includes(s.key)).map(({ key, label, icon }) => {
                  const Icon = icon;
                  return (
                    <button
                      key={key}
                      type="button"
                      data-nav-item
                      onClick={() => { setActiveModule('CL'); setActiveSection(key); }}
                      className={sidebarSubItemClass(activeModule === 'CL' && activeSection === key)}
                    >
                      <span className="flex items-center gap-2">
                        <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                        {label}
                      </span>
                      <span className={SIDEBAR_COUNT}>{sectionCounts[key] || 0}</span>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* IDP */}
            <div>
              <button
                type="button"
                data-nav-item
                onClick={() => { setActiveModule('IDP'); setActiveIDPSection('ALL'); }}
                aria-current={activeModule === 'IDP' ? 'page' : undefined}
                className={navItemClass(activeModule === 'IDP', 'blue')}
              >
                <BookOpenIcon className="h-5 w-5 shrink-0" aria-hidden="true" />
                <span>IDP Leveling</span>
              </button>

              <p className={SIDEBAR_HEADING}>IDP sections</p>

              <div className="space-y-0.5">
                <button
                  type="button"
                  data-nav-item
                  onClick={() => { setActiveModule('IDP'); setActiveIDPSection('ALL'); }}
                  className={sidebarSubItemClass(activeModule === 'IDP' && activeIDPSection === 'ALL')}
                >
                  <span className="flex items-center gap-2">
                    <Squares2X2Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    All
                  </span>
                  <span className={SIDEBAR_COUNT}>{allIncomingIDP.length}</span>
                </button>

                {/* Action Required */}
                <button
                  type="button"
                  onClick={() => setShowIdpAction((v) => !v)}
                  aria-expanded={showIdpAction}
                  className={sidebarSubItemClass(false)}
                >
                  <span className="flex items-center gap-2">
                    {(showIdpAction ? <ChevronDownIcon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />)}
                    <ExclamationTriangleIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    Action Required
                  </span>
                  <span className={SIDEBAR_COUNT}>{idpActionRequiredCount}</span>
                </button>
                {showIdpAction && (
                  <div className="ml-4 space-y-0.5 border-l border-blue-800 pl-2">
                    {IDP_STATUS_SECTIONS.filter(s => ['DRAFT', 'RETURNED', 'FOR_COMPLETION', 'PENDING_HR'].includes(s.key)).map(({ key, label, icon }) => {
                      const Icon = icon;
                      const count = allIncomingIDP.filter(i => i.status === key && (selectedDepartment === 'ALL' || !selectedDepartment || i.department_name === selectedDepartment)).length;
                      return (
                        <button
                          key={key}
                          type="button"
                          data-nav-item
                          onClick={() => { setActiveModule('IDP'); setActiveIDPSection(key); }}
                          className={sidebarSubItemClass(activeModule === 'IDP' && activeIDPSection === key)}
                        >
                          <span className="flex items-center gap-2">
                            <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                            {label}
                          </span>
                          <span className={SIDEBAR_COUNT}>{count || 0}</span>
                        </button>
                      );
                    })}
                  </div>
                )}

                {/* In Review */}
                <button
                  type="button"
                  onClick={() => setShowIdpInReview((v) => !v)}
                  aria-expanded={showIdpInReview}
                  className={sidebarSubItemClass(false)}
                >
                  <span className="flex items-center gap-2">
                    {(showIdpInReview ? <ChevronDownIcon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" /> : <ChevronRightIcon className="h-3.5 w-3.5 shrink-0" aria-hidden="true" />)}
                    <ClockIcon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    In Review
                  </span>
                  <span className={SIDEBAR_COUNT}>{idpInReviewCount}</span>
                </button>
                {showIdpInReview && (
                  <div className="ml-4 space-y-0.5 border-l border-blue-800 pl-2">
                    {IDP_STATUS_SECTIONS.filter(s => ['PENDING_MANAGER', 'PENDING_AM', 'PENDING_EMPLOYEE'].includes(s.key)).map(({ key, label, icon }) => {
                      const Icon = icon;
                      const count = allIncomingIDP.filter(i => i.status === key && (selectedDepartment === 'ALL' || !selectedDepartment || i.department_name === selectedDepartment)).length;
                      return (
                        <button
                          key={key}
                          type="button"
                          data-nav-item
                          onClick={() => { setActiveModule('IDP'); setActiveIDPSection(key); }}
                          className={sidebarSubItemClass(activeModule === 'IDP' && activeIDPSection === key)}
                        >
                          <span className="flex items-center gap-2">
                            <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                            {label}
                          </span>
                          <span className={SIDEBAR_COUNT}>{count || 0}</span>
                        </button>
                      );
                    })}
                  </div>
                )}

                {/* Other individual status sections that don't fit in groups */}
                {IDP_STATUS_SECTIONS.filter(s => !['DRAFT', 'RETURNED', 'FOR_COMPLETION', 'PENDING_HR', 'PENDING_MANAGER', 'PENDING_AM', 'PENDING_EMPLOYEE'].includes(s.key)).map(({ key, label, icon }) => {
                  const Icon = icon;
                  const count = allIncomingIDP.filter(i => i.status === key && (selectedDepartment === 'ALL' || !selectedDepartment || i.department_name === selectedDepartment)).length;
                  return (
                    <button
                      key={key}
                      type="button"
                      data-nav-item
                      onClick={() => { setActiveModule('IDP'); setActiveIDPSection(key); }}
                      className={sidebarSubItemClass(activeModule === 'IDP' && activeIDPSection === key)}
                    >
                      <span className="flex items-center gap-2">
                        <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                        {label}
                      </span>
                      <span className={SIDEBAR_COUNT}>{count || 0}</span>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Department selector in sidebar for quick filtering */}

          </nav>
        </div>

        <div className="border-t border-blue-800 p-3">
          <button type="button" onClick={handleLogout} className={LOGOUT_BUTTON_BLUE}>
            <ArrowRightOnRectangleIcon className="h-5 w-5 shrink-0" aria-hidden="true" />
            <span>Sign out</span>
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
              HR Dashboard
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
              aria-expanded={showDateSearch}
              className={dateSearch.enabled ? `${BTN_SECONDARY} border-blue-600/40 bg-blue-50 text-blue-600 hover:bg-blue-50` : BTN_SECONDARY}
            >
              <CalendarDaysIcon className="h-4 w-4" aria-hidden="true" />
              {dateSearch.enabled ? 'Date filter active' : 'Search by date'}
            </button>
            <button
              type="button"
              onClick={() => navigate('/hr/employees')}
              className={BTN_SECONDARY}
            >
              <UsersIcon className="h-4 w-4" aria-hidden="true" />
              Employee management
            </button>
            <button
              type="button"
              onClick={openExportModal}
              className={BTN_PRIMARY}
            >
              <ArrowDownTrayIcon className="h-4 w-4" aria-hidden="true" />
              Export CSV
            </button>
          </div>

          {/* Date Search Panel */}
          {showDateSearch && (
            <div className={`${CARD} mb-6 p-5`}>
              <div className="mb-4 flex items-center justify-between gap-4">
                <h3 className="flex items-center gap-2 text-base font-semibold text-gray-800">
                  <CalendarDaysIcon className="h-5 w-5 text-gray-400" aria-hidden="true" />
                  Search records by date range
                </h3>
                <button
                  type="button"
                  onClick={() => setShowDateSearch(false)}
                  aria-label="Close date search"
                  className="-mr-1.5 flex h-8 w-8 items-center justify-center rounded-md text-gray-400 transition-colors duration-150 hover:bg-gray-100 hover:text-gray-800"
                >
                  <XMarkIcon className="h-5 w-5" aria-hidden="true" />
                </button>
              </div>

              <div className="grid grid-cols-1 items-end gap-4 md:grid-cols-2 lg:grid-cols-4">
                <div>
                  <label htmlFor="hr-date-start" className={LABEL}>Start date</label>
                  <input
                    id="hr-date-start"
                    type="date"
                    value={dateSearch.startDate}
                    onChange={(e) => setDateSearch(prev => ({ ...prev, startDate: e.target.value }))}
                    className={INPUT}
                  />
                </div>

                <div>
                  <label htmlFor="hr-date-end" className={LABEL}>End date</label>
                  <input
                    id="hr-date-end"
                    type="date"
                    value={dateSearch.endDate}
                    onChange={(e) => setDateSearch(prev => ({ ...prev, endDate: e.target.value }))}
                    className={INPUT}
                  />
                </div>

                <div className="flex gap-2">
                  <button
                    type="button"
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
                      type="button"
                      onClick={clearDateSearch}
                      className={`${BTN_SECONDARY} w-full`}
                    >
                      Clear filter
                    </button>
                  )}
                </div>
              </div>

              {dateSearch.enabled && (
                <div className="mt-4 flex items-start gap-2 rounded-md border border-gray-200 bg-gray-50 px-4 py-3 text-sm text-gray-700">
                  <InformationCircleIcon className="mt-0.5 h-4 w-4 shrink-0 text-gray-400" aria-hidden="true" />
                  <p>
                    <span className="font-medium text-gray-800">Active date filter:</span>
                    {dateSearch.startDate && ` From ${new Date(dateSearch.startDate).toLocaleDateString()}`}
                    {dateSearch.endDate && ` To ${new Date(dateSearch.endDate).toLocaleDateString()}`}
                    {!dateSearch.startDate && !dateSearch.endDate && ' No date range specified'}
                  </p>
                </div>
              )}
            </div>
          )}

          {/* Removed error and loading UI as those states are not used */}

          <section className="mb-8 grid grid-cols-1 gap-4 @xl:grid-cols-3">
            {activeModule === 'CL' ? (
              <>
                <StatCard
                  label="CL – Pending HR"
                  value={summary.clPending}
                  icon={ClockIcon}
                  gradientClass="from-yellow-400 to-orange-500"
                />
                <StatCard
                  label="CL – Returns"
                  value={summary.clReturned}
                  icon={ArrowUturnLeftIcon}
                  gradientClass="from-red-400 to-red-600"
                />
                <StatCard
                  label="CL – Approved"
                  value={summary.clApproved}
                  icon={CheckCircleIcon}
                  gradientClass="from-emerald-400 to-emerald-700"
                />
              </>
            ) : (
              // IDP Summary
              (() => {
                const pendingHR = filteredIncomingIDPs.filter(i => i.status === 'PENDING_HR').length;
                const returns = filteredIncomingIDPs.filter(i => i.status === 'DRAFT' || i.status === 'RETURNED').length;
                const approved = filteredIncomingIDPs.filter(i => i.status === 'CYCLE_COMPLETED').length;
                return (
                  <>
                    <StatCard label="IDP – Pending HR" value={pendingHR} icon={ClockIcon} gradientClass="from-yellow-400 to-orange-500" />
                    <StatCard label="IDP – Returns" value={returns} icon={ArrowUturnLeftIcon} gradientClass="from-red-400 to-red-600" />
                    <StatCard label="IDP – Cycle Completed" value={approved} icon={CheckCircleIcon} gradientClass="from-emerald-400 to-emerald-700" />
                  </>
                );
              })()
            )}
          </section>

          <section>
            <SectionHeader
              title={
                <>
                  {activeLabel}
                  {selectedDepartment && selectedDepartment !== 'ALL' && <span className="ml-2 font-normal text-gray-500">– {selectedDepartment}</span>}
                </>
              }
              aside={
                dateSearch.enabled && (
                  <span className={BADGE}>
                    <span className="font-semibold">Date filtered:</span>
                    <span className="ml-1">
                      {activeModule === 'CL'
                        ? `${filteredIncomingCLs.length} CL records`
                        : `${filteredIncomingIDPs.length} IDP records`
                      }
                    </span>
                  </span>
                )
              }
            />

            {activeModule === 'CL' ? (
            activeSection === 'ALL' ? (
              /* All Sections View */
              <>
                {CL_STATUS_SECTIONS.map(({ key, label }) => {
                  const items = getPaginatedCLByStatus(key);
                  const totalItems = filteredIncomingCLs.filter(cl => cl.status === key).length;
                  return (
                    <div key={key} className="mb-8">
                      <SectionHeader
                        as="h3"
                        className="mb-3"
                        title={label}
                        aside={<span className={BADGE}>{totalItems} total</span>}
                      />
                      {items.length === 0 ? (
                        <EmptyState title="No employees in this status." />
                      ) : (
                        <CLTable data={items} onCLClick={handleCLClick} />
                      )}
                    </div>
                  );
                })}
                {/* CL Pagination Controls for ALL view */}
                {filteredIncomingCLs.length > clPagination.itemsPerPage && (
                  <div className={PAGINATION_BAR}>
                    <div className="flex flex-wrap items-center gap-4">
                      <span className="text-sm tabular-nums text-gray-500">
                        Showing {((clPagination.currentPage - 1) * clPagination.itemsPerPage) + 1} to{' '}
                        {Math.min(clPagination.currentPage * clPagination.itemsPerPage, filteredIncomingCLs.length)} of{' '}
                        {filteredIncomingCLs.length} entries
                      </span>
                      <select
                        value={clPagination.itemsPerPage}
                        onChange={(e) => setClPagination(prev => ({ ...prev, itemsPerPage: Number(e.target.value), currentPage: 1 }))}
                        aria-label="Rows per page"
                        className={PAGE_SIZE_SELECT}
                      >
                        <option value={5}>5 per page</option>
                        <option value={10}>10 per page</option>
                        <option value={20}>20 per page</option>
                        <option value={50}>50 per page</option>
                      </select>
                    </div>
                    <div className="flex items-center gap-2">
                      <button
                        type="button"
                        onClick={() => setClPagination(prev => ({ ...prev, currentPage: Math.max(1, prev.currentPage - 1) }))}
                        disabled={clPagination.currentPage === 1}
                        className={BTN_ROW}
                      >
                        Previous
                      </button>
                      <span className="text-sm tabular-nums text-gray-500">
                        {clPagination.currentPage} of {totalCLPages}
                      </span>
                      <button
                        type="button"
                        onClick={() => setClPagination(prev => ({ ...prev, currentPage: Math.min(totalCLPages, prev.currentPage + 1) }))}
                        disabled={clPagination.currentPage === totalCLPages}
                        className={BTN_ROW}
                      >
                        Next
                      </button>
                    </div>
                  </div>
                )}
              </>
            ) : (
              /* Single Section View */
              (() => {
                const items = getPaginatedCLByStatus(activeSection);
                const totalItems = filteredIncomingCLs.filter(cl => cl.status === activeSection).length;
                if (totalItems === 0) {
                  return <EmptyState title="No employees in this status." />;
                }
                return (
                  <>
                    <CLTable data={items} onCLClick={handleCLClick} />
                    {/* CL Pagination Controls for single section view */}
                    {totalItems > clPagination.itemsPerPage && (
                      <div className={PAGINATION_BAR}>
                        <div className="flex flex-wrap items-center gap-4">
                          <span className="text-sm tabular-nums text-gray-500">
                            Showing {((clPagination.currentPage - 1) * clPagination.itemsPerPage) + 1} to{' '}
                            {Math.min(clPagination.currentPage * clPagination.itemsPerPage, totalItems)} of{' '}
                            {totalItems} entries
                          </span>
                          <select
                            value={clPagination.itemsPerPage}
                            onChange={(e) => setClPagination(prev => ({ ...prev, itemsPerPage: Number(e.target.value), currentPage: 1 }))}
                            aria-label="Rows per page"
                        className={PAGE_SIZE_SELECT}
                          >
                            <option value={5}>5 per page</option>
                            <option value={10}>10 per page</option>
                            <option value={20}>20 per page</option>
                            <option value={50}>50 per page</option>
                          </select>
                        </div>
                        <div className="flex items-center gap-2">
                          <button
                            type="button"
                            onClick={() => setClPagination(prev => ({ ...prev, currentPage: Math.max(1, prev.currentPage - 1) }))}
                            disabled={clPagination.currentPage === 1}
                            className={BTN_ROW}
                          >
                            Previous
                          </button>
                          <span className="text-sm tabular-nums text-gray-500">
                            {clPagination.currentPage} of {Math.ceil(totalItems / clPagination.itemsPerPage)}
                          </span>
                          <button
                            type="button"
                            onClick={() => setClPagination(prev => ({ ...prev, currentPage: Math.min(Math.ceil(totalItems / clPagination.itemsPerPage), prev.currentPage + 1) }))}
                            disabled={clPagination.currentPage === Math.ceil(totalItems / clPagination.itemsPerPage)}
                            className={BTN_ROW}
                          >
                            Next
                          </button>
                        </div>
                      </div>
                    )}
                  </>
                );
              })()
            )
            ) : (
            // IDP Module
            idpLoading ? (
              <div className={CARD}><LoadingState label="Loading IDPs…" /></div>
            ) : idpError ? (
              <div className={ALERT_ERROR} role="alert">{idpError}</div>
            ) : activeIDPSection === 'ALL' ? (
              <>
                {IDP_STATUS_SECTIONS.map(({ key, label }) => {
                  const items = getPaginatedIDPByStatus(key);
                  const totalItems = filteredIncomingIDPs.filter(idp => idp.status === key).length;
                  return (
                    <div key={key} className="mb-8">
                      <SectionHeader
                        as="h3"
                        className="mb-3"
                        title={label}
                        aside={<span className={BADGE}>{totalItems} total</span>}
                      />
                      {items.length === 0 ? (
                        <EmptyState title="No employees in this status." />
                      ) : (
                        <IDPTable 
                          data={items} 
                          goTo={goTo}
                        />
                      )}
                    </div>
                  );
                })}
                {/* IDP Pagination Controls for ALL view */}
                {filteredIncomingIDPs.length > idpPagination.itemsPerPage && (
                  <div className={PAGINATION_BAR}>
                    <div className="flex flex-wrap items-center gap-4">
                      <span className="text-sm tabular-nums text-gray-500">
                        Showing {((idpPagination.currentPage - 1) * idpPagination.itemsPerPage) + 1} to{' '}
                        {Math.min(idpPagination.currentPage * idpPagination.itemsPerPage, filteredIncomingIDPs.length)} of{' '}
                        {filteredIncomingIDPs.length} entries
                      </span>
                      <select
                        value={idpPagination.itemsPerPage}
                        onChange={(e) => setIdpPagination(prev => ({ ...prev, itemsPerPage: Number(e.target.value), currentPage: 1 }))}
                        aria-label="Rows per page"
                        className={PAGE_SIZE_SELECT}
                      >
                        <option value={5}>5 per page</option>
                        <option value={10}>10 per page</option>
                        <option value={20}>20 per page</option>
                        <option value={50}>50 per page</option>
                      </select>
                    </div>
                    <div className="flex items-center gap-2">
                      <button
                        type="button"
                        onClick={() => setIdpPagination(prev => ({ ...prev, currentPage: Math.max(1, prev.currentPage - 1) }))}
                        disabled={idpPagination.currentPage === 1}
                        className={BTN_ROW}
                      >
                        Previous
                      </button>
                      <span className="text-sm tabular-nums text-gray-500">
                        {idpPagination.currentPage} of {totalIDPPages}
                      </span>
                      <button
                        type="button"
                        onClick={() => setIdpPagination(prev => ({ ...prev, currentPage: Math.min(totalIDPPages, prev.currentPage + 1) }))}
                        disabled={idpPagination.currentPage === totalIDPPages}
                        className={BTN_ROW}
                      >
                        Next
                      </button>
                    </div>
                  </div>
                )}
              </>
            ) : (
              (() => {
                const items = getPaginatedIDPByStatus(activeIDPSection);
                const totalItems = filteredIncomingIDPs.filter(idp => idp.status === activeIDPSection).length;
                if (totalItems === 0) {
                  return <EmptyState title="No employees in this status." />;
                }
                return (
                  <>
                    <IDPTable 
                      data={items} 
                      goTo={goTo}
                    />
                    {/* IDP Pagination Controls for single section view */}
                    {totalItems > idpPagination.itemsPerPage && (
                      <div className={PAGINATION_BAR}>
                        <div className="flex flex-wrap items-center gap-4">
                          <span className="text-sm tabular-nums text-gray-500">
                            Showing {((idpPagination.currentPage - 1) * idpPagination.itemsPerPage) + 1} to{' '}
                            {Math.min(idpPagination.currentPage * idpPagination.itemsPerPage, totalItems)} of{' '}
                            {totalItems} entries
                          </span>
                          <select
                            value={idpPagination.itemsPerPage}
                            onChange={(e) => setIdpPagination(prev => ({ ...prev, itemsPerPage: Number(e.target.value), currentPage: 1 }))}
                            aria-label="Rows per page"
                        className={PAGE_SIZE_SELECT}
                          >
                            <option value={5}>5 per page</option>
                            <option value={10}>10 per page</option>
                            <option value={20}>20 per page</option>
                            <option value={50}>50 per page</option>
                          </select>
                        </div>
                        <div className="flex items-center gap-2">
                          <button
                            type="button"
                            onClick={() => setIdpPagination(prev => ({ ...prev, currentPage: Math.max(1, prev.currentPage - 1) }))}
                            disabled={idpPagination.currentPage === 1}
                            className={BTN_ROW}
                          >
                            Previous
                          </button>
                          <span className="text-sm tabular-nums text-gray-500">
                            {idpPagination.currentPage} of {Math.ceil(totalItems / idpPagination.itemsPerPage)}
                          </span>
                          <button
                            type="button"
                            onClick={() => setIdpPagination(prev => ({ ...prev, currentPage: Math.min(Math.ceil(totalItems / idpPagination.itemsPerPage), prev.currentPage + 1) }))}
                            disabled={idpPagination.currentPage === Math.ceil(totalItems / idpPagination.itemsPerPage)}
                            className={BTN_ROW}
                          >
                            Next
                          </button>
                        </div>
                      </div>
                    )}
                  </>
                );
              })()
            )
          )}
          </section>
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
            {/* Filters: ALL / CL / IDP */}
            <div className="flex items-center justify-between gap-2">
              <FilterTabs value={notificationFilter} onChange={setNotificationFilter} />
              {unreadCount > 0 && (
                <button type="button" onClick={handleMarkAllAsRead} className={BTN_LINK}>
                  Mark all read
                </button>
              )}
            </div>
          </div>

          <div className="no-scrollbar flex-1 space-y-0.5 overflow-y-auto p-2">
            {filteredNotifications.length === 0 ? (
              <p className="px-2 py-6 text-center text-sm text-gray-500">No notifications.</p>
            ) : (
              filteredNotifications.map((n, idx) => {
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
              count={filteredRecentActions.length}
              onExpand={() => setShowFullRecentActions(true)}
            />
            {/* Filters: ALL / CL / IDP */}
            <FilterTabs
              value={recentActionFilter}
              onChange={(filter) => {
                setRecentActionFilter(filter);
                setRecentActionsPagination(prev => ({ ...prev, currentPage: 1 }));
              }}
            />
          </div>

          <div className="no-scrollbar flex-1 overflow-y-auto p-3">
            {filteredRecentActions.length === 0 ? (
              <p className="px-1 py-6 text-center text-sm text-gray-500">No recent actions.</p>
            ) : (
              <>
                <table className="w-full table-fixed text-xs">
                  <thead className="sticky top-0 bg-white">
                    <tr className="border-b border-gray-200">
                      <th className="px-2 py-1.5 text-left text-[11px] font-semibold uppercase tracking-wide text-gray-500">Action</th>
                      <th className="w-20 px-2 py-1.5 text-right text-[11px] font-semibold uppercase tracking-wide text-gray-500">Date</th>
                    </tr>
                  </thead>
                  <tbody>
                    {paginatedRecentActions.map((a, idx) => (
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

                {/* Pagination Controls */}
                {totalRecentActionPages > 1 && (
                  <div className="mt-2 flex items-center justify-between gap-2 border-t border-gray-200 px-1 pt-3">
                    <button
                      type="button"
                      onClick={() => setRecentActionsPagination(prev => ({
                        ...prev,
                        currentPage: Math.max(1, prev.currentPage - 1)
                      }))}
                      disabled={recentActionsPagination.currentPage === 1}
                      className={BTN_ROW}
                    >
                      Previous
                    </button>

                    <span className="text-[11px] tabular-nums text-gray-500">
                      {recentActionsPagination.currentPage} of {totalRecentActionPages}
                    </span>

                    <button
                      type="button"
                      onClick={() => setRecentActionsPagination(prev => ({
                        ...prev,
                        currentPage: Math.min(totalRecentActionPages, prev.currentPage + 1)
                      }))}
                      disabled={recentActionsPagination.currentPage === totalRecentActionPages}
                      className={BTN_ROW}
                    >
                      Next
                    </button>
                  </div>
                )}
              </>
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
        onProceed={() => proceedToNotificationLink(notificationModalState.notification)}
        onClose={closeNotificationModal}
      />

      <ProfileModal
        open={profileModalOpen}
        user={user}
        department={department}
        position={position}
        onClose={() => setProfileModalOpen(false)}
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
        title="Export data"
        onDismiss={closeExportModal}
        size="md"
        bodyClassName="space-y-5 px-5 py-5"
        footer={
          <>
            <button
              type="button"
              onClick={closeExportModal}
              className={BTN_SECONDARY}
              disabled={exportModal.loading}
            >
              Cancel
            </button>
            <button
              type="button"
              onClick={handleExportCSV}
              className={BTN_PRIMARY}
              disabled={exportModal.loading || !exportModal.startDate || !exportModal.endDate}
              title={!exportModal.startDate || !exportModal.endDate ? 'Please select both start and end dates' : ''}
            >
              {exportModal.loading ? (
                <>
                  <Spinner />
                  Exporting…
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
          <label htmlFor="hr-export-module" className={LABEL}>Module</label>
          <select
            id="hr-export-module"
            value={exportModal.module}
            onChange={(e) => setExportModal(prev => ({ ...prev, module: e.target.value, selectedStatus: 'ALL' }))}
            className={SELECT}
          >
            <option value="CL">Competency Leveling (CL)</option>
            <option value="IDP">Individual Development Plan (IDP)</option>
          </select>
        </div>

        <div>
          <label htmlFor="hr-export-department" className={LABEL}>
            Department
            <span className="ml-2 font-normal text-gray-500">(You can change this for export)</span>
          </label>
          <select
            id="hr-export-department"
            value={exportModal.department}
            onChange={(e) => setExportModal(prev => ({ ...prev, department: e.target.value }))}
            className={SELECT}
          >
            <option value="ALL">All Departments</option>
            {departments && departments.length > 0 ? (
              departments.map(dept => (
                <option key={dept} value={dept}>
                  {dept}
                </option>
              ))
            ) : (
              allDepartments && allDepartments.length > 0 && allDepartments.map(dept => (
                <option key={dept.id || dept.name} value={dept.name}>
                  {dept.name}
                </option>
              ))
            )}
          </select>
        </div>

        <div className="grid grid-cols-2 gap-4">
          <div>
            <label htmlFor="hr-export-start" className={LABEL}>Start date</label>
            <input
              id="hr-export-start"
              type="date"
              value={exportModal.startDate}
              onChange={(e) => setExportModal(prev => ({ ...prev, startDate: e.target.value }))}
              className={INPUT}
              max={exportModal.endDate || new Date().toISOString().split('T')[0]}
            />
          </div>

          <div>
            <label htmlFor="hr-export-end" className={LABEL}>End date</label>
            <input
              id="hr-export-end"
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
          <label htmlFor="hr-export-status" className={LABEL}>Status filter</label>
          <select
            id="hr-export-status"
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

      {/* CL Details Modal */}
      <Dialog
        open={clDetailsModal.open}
        title={`Competency Leveling Details ${clDetailsModal.details?.id ? `(CL #${clDetailsModal.details.id})` : ''}`}
        onDismiss={closeCLDetailsModal}
        size="2xl"
        bodyClassName="px-5 py-5"
        footer={
          <>
            <button
              type="button"
              onClick={closeCLDetailsModal}
              className={BTN_SECONDARY}
            >
              Close
            </button>
            {clDetailsModal.details?.id && (
              <button
                type="button"
                onClick={() => {
                  closeCLDetailsModal();
                  goTo(`/futura/cl/hr/review/${clDetailsModal.details.id}`);
                }}
                className={BTN_PRIMARY}
              >
                Go to Review Form
              </button>
            )}
          </>
        }
      >
        {clDetailsModal.loading && (
          <LoadingState label="Loading CL details…" />
        )}

        {!clDetailsModal.loading && !clDetailsModal.details && (
          <p className="py-8 text-center text-sm text-gray-500">
            No details available.
          </p>
        )}

        {!clDetailsModal.loading && clDetailsModal.details && (
          <div className="space-y-6">
            {/* Basic Info */}
            <section className={`${CARD} p-4`}>
              <h4 className="mb-3 text-sm font-semibold text-gray-800">Basic Information</h4>
              <dl className="grid grid-cols-1 gap-x-6 gap-y-3 text-sm md:grid-cols-2">
                <div className="flex gap-2">
                  <dt className="text-gray-500">CL ID:</dt>
                  <dd className="font-medium text-gray-800">{clDetailsModal.details.id}</dd>
                </div>
                <div className="flex gap-2">
                  <dt className="text-gray-500">Employee:</dt>
                  <dd className="font-medium text-gray-800">{clDetailsModal.details.employee_name}</dd>
                </div>
                <div className="flex gap-2">
                  <dt className="text-gray-500">Supervisor:</dt>
                  <dd className="font-medium text-gray-800">{clDetailsModal.details.supervisor_name}</dd>
                </div>
                <div className="flex items-center gap-2">
                  <dt className="text-gray-500">Status:</dt>
                  <dd><span className={statusBadgeClass(clDetailsModal.details.status)}>{displayStatus(clDetailsModal.details.status)}</span></dd>
                </div>
                <div className="flex gap-2">
                  <dt className="text-gray-500">Department:</dt>
                  <dd className="font-medium text-gray-800">{clDetailsModal.details.department_name || 'N/A'}</dd>
                </div>
                <div className="flex gap-2">
                  <dt className="text-gray-500">Total Score:</dt>
                  <dd className="font-medium tabular-nums text-gray-800">{clDetailsModal.details.total_score || 'N/A'}</dd>
                </div>
                <div className="flex gap-2 md:col-span-2">
                  <dt className="text-gray-500">Created:</dt>
                  <dd className="font-medium text-gray-800">
                    {clDetailsModal.details.created_at ? new Date(clDetailsModal.details.created_at).toLocaleString() : 'N/A'}
                  </dd>
                </div>
              </dl>
            </section>

            {/* Competency Items */}
            {clDetailsModal.details.items && clDetailsModal.details.items.length > 0 && (
              <div className={TABLE_WRAP}>
                <h4 className="border-b border-gray-200 px-4 py-3 text-sm font-semibold text-gray-800">Competency Assessment Items</h4>
                <div className="overflow-x-auto">
                  <table className={TABLE}>
                    <thead className={THEAD}>
                      <tr>
                        <Th>Competency</Th>
                        <Th className="text-center">Weight (%)</Th>
                        <Th className="text-center">MPLR</Th>
                        <Th className="text-center">Level</Th>
                        <Th className="text-center">Score</Th>
                        <Th>Comments (Justification / Trainings / Certificates, Etc)</Th>
                        <Th className="text-center">PDF</Th>
                      </tr>
                    </thead>
                    <tbody className={TBODY}>
                      {clDetailsModal.details.items.map((item, idx) => (
                        <tr key={idx} className={TR}>
                          <Td className="text-gray-800">{item.competency_name || 'N/A'}</Td>
                          <Td className="text-center tabular-nums">{item.weight || 0}%</Td>
                          <Td className="text-center tabular-nums">{item.mplr || 'N/A'}</Td>
                          <Td className="text-center font-medium tabular-nums text-gray-800">{item.assigned_level || 'N/A'}</Td>
                          <Td className="text-center font-semibold tabular-nums text-gray-800">
                            {((item.weight / 100) * item.assigned_level).toFixed(2)}
                          </Td>
                          <Td className="text-xs">{item.justification || '-'}</Td>
                          <Td className="text-center">
                            {item.pdf_path ? (
                              <a
                                href={`${import.meta.env.VITE_API_BASE_URL}/${String(item.pdf_path).replace(/\\/g, '/').replace(/^\/+/, '')}`}
                                target="_blank"
                                rel="noopener noreferrer"
                                className={BTN_ROW}
                              >
                                View
                              </a>
                            ) : (
                              <span className="text-xs text-gray-400">-</span>
                            )}
                          </Td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            )}

            {/* Remarks */}
            {clDetailsModal.details.remarks && (
              <section className={`${CARD} p-4`}>
                <h4 className="mb-2 text-sm font-semibold text-gray-800">Remarks</h4>
                <p className="whitespace-pre-wrap text-sm text-gray-700">{clDetailsModal.details.remarks}</p>
              </section>
            )}

            {/* Decisions */}
            {(clDetailsModal.details.hr_decision || clDetailsModal.details.manager_decision) && (
              <section className={`${CARD} p-4`}>
                <h4 className="mb-3 text-sm font-semibold text-gray-800">Review Decisions</h4>
                <div className="space-y-3 text-sm">
                  {clDetailsModal.details.hr_decision && (
                    <div>
                      <span className="text-gray-500">HR Decision:</span>
                      <span className="ml-2 font-medium text-gray-800">{clDetailsModal.details.hr_decision}</span>
                      {clDetailsModal.details.hr_remarks && (
                        <p className="mt-1 border-l-2 border-gray-200 pl-3 text-xs text-gray-600">{clDetailsModal.details.hr_remarks}</p>
                      )}
                    </div>
                  )}
                  {clDetailsModal.details.manager_decision && (
                    <div>
                      <span className="text-gray-500">Manager Decision:</span>
                      <span className="ml-2 font-medium text-gray-800">{clDetailsModal.details.manager_decision}</span>
                      {clDetailsModal.details.manager_remarks && (
                        <p className="mt-1 border-l-2 border-gray-200 pl-3 text-xs text-gray-600">{clDetailsModal.details.manager_remarks}</p>
                      )}
                    </div>
                  )}
                </div>
              </section>
            )}
          </div>
        )}
      </Dialog>
    </div>
  );
}

// Helper to determine explicit completed statuses (shared for HR dashboard tables)
function _isCompletedStatus(status) {
  if (!status) return false;
  const s = String(status).trim().toLowerCase();
  return COMPLETION_STATUS_OPTIONS.slice(2).some(opt => String(opt).toLowerCase() === s || s.startsWith('completed'));
}

/* COMPONENTS */

function CLTable({ data, onCLClick }) {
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
              <Th>Supervisor</Th>
              <Th>Status</Th>
              <Th>Score</Th>
              <Th>Submitted At</Th>
              <Th className="text-right">Actions</Th>
            </tr>
          </thead>

          <tbody className={TBODY}>
            {data.map((item, idx) => (
              <tr key={`${item.id}-${idx}`} className={TR}>
                <Td className="font-medium text-gray-800">{item.id}</Td>
                <Td className="text-gray-800">{item.employee_name}</Td>
                <Td>{item.employee_code || item.employee_id}</Td>
                <Td>{item.department_name}</Td>
                <Td>{item.position_title}</Td>
                <Td>{item.supervisor_name || '-'}</Td>
                <Td>
                  <span className={statusBadgeClass(item.status)}>
                    {item.status === 'DRAFT'
                      ? (item.submitted_at
                          ? (item.awaiting_approval_from
                              ? `Returned from ${item.awaiting_approval_from.replace('PENDING_', '').replace(/_/g, ' ')}`
                              : 'Returned to supervisor')
                          : 'Draft - Not Submitted')
                      : displayStatus(item.status)}
                  </span>
                </Td>
                <Td className="tabular-nums">{item.total_score != null ? item.total_score : '-'}</Td>
                <Td className="whitespace-nowrap text-gray-500">{item.submitted_at ? new Date(item.submitted_at).toLocaleString() : (item.created_at ? new Date(item.created_at).toLocaleString() : '-')}</Td>

                <Td className="text-right">
                  <div className="flex flex-wrap justify-end gap-2">
                    <button
                      type="button"
                      onClick={(e) => {
                        e.stopPropagation();
                        onCLClick(item.id);
                      }}
                      className={BTN_ROW}
                    >
                      Review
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

function IDPTable({ data, goTo }) {

  return (
    <div className={TABLE_WRAP}>
      <div className="overflow-x-auto">
        <table className={TABLE}>
          <thead className={THEAD}>
            <tr>
              <Th>IDP ID</Th>
              <Th>Employee</Th>
              <Th>Employee ID</Th>
              <Th>Department</Th>
              <Th>Position</Th>
              <Th>Supervisor</Th>
              <Th>Status</Th>
              <Th>Submitted At</Th>
              <Th className="text-right">Actions</Th>
            </tr>
          </thead>

          <tbody className={TBODY}>
            {data.map((item, idx) => {
              return (
                <tr key={`${item.id}-${idx}`} className={TR}>
                  <Td className="font-medium text-gray-800">{item.id}</Td>
                  <Td className="text-gray-800">{item.employee_name}</Td>
                  <Td>{item.employee_code || item.employee_id}</Td>
                  <Td>{item.department_name}</Td>
                  <Td>{item.position_title || '-'}</Td>
                  <Td>{item.supervisor_name || '-'}</Td>
                  <Td><span className={statusBadgeClass(item.status)}>{displayStatus(item.status)}</span></Td>
                  <Td className="whitespace-nowrap text-gray-500">{item.submitted_at ? new Date(item.submitted_at).toLocaleString() : (item.created_at ? new Date(item.created_at).toLocaleString() : '-')}</Td>

                  <Td className="text-right">
                    <div className="flex flex-wrap justify-end gap-2">
                      <button
                        type="button"
                        onClick={(e) => { e.stopPropagation(); goTo(`/futura/hr/idp/${item.id}?viewOnly=true`); }}
                        className={BTN_ROW}
                      >
                        View
                      </button>
                    </div>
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

    async function checkIfActionNeeded() {
      try {
        const url = notification.url || '';
        const msg = String(notification.message || '').toLowerCase();
        if (msg.includes('acknowledg') || msg.includes('acknowledged') || msg.includes('requires completion per hr')) {
          setCanProceed(false);
          return;
        }

        if (url.includes('/cl/hr/review/') || url.includes('/cl/supervisor/review/')) {
          const clean = String(url).split('?')[0].split('#')[0];
          const parts = clean.split('/').filter(Boolean);
          const id = parts[parts.length - 1];
          if (!id) { setCanProceed(true); return; }
          const data = await apiRequest(`/api/cl/${id}`);
          const status = (data && data.status) ? String(data.status).toUpperCase() : '';
          setCanProceed(['PENDING_HR', 'PENDING_SUPERVISOR', 'RETURNED'].includes(status));
        } else if (url.includes('/idp/hr/review/') || url.includes('/idp/supervisor/review/')) {
          const clean = String(url).split('?')[0].split('#')[0];
          const parts = clean.split('/').filter(Boolean);
          const id = parts[parts.length - 1];
          if (!id) { setCanProceed(true); return; }
          const res = await apiRequest(`/api/idp/${id}`);
          const status = (res && res.header && res.header.status) ? String(res.header.status).toUpperCase() : '';
          setCanProceed(['PENDING_HR', 'PENDING_SUPERVISOR', 'RETURNED'].includes(status));
        } else {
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

function FullRecentActionsModal({ open, recentActions, onClose }) {
  const [dateFilter, setDateFilter] = useState({ startDate: '', endDate: '' });
  const [searchTerm, setSearchTerm] = useState('');
  const [currentPage, setCurrentPage] = useState(1);
  const itemsPerPage = 10;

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

    // Search term filtering (search in title, description)
    if (searchTerm.trim()) {
      const search = searchTerm.toLowerCase();
      const matchTitle = (a.title || '').toLowerCase().includes(search);
      const matchDescription = (a.description || '').toLowerCase().includes(search);
      if (!matchTitle && !matchDescription) return false;
    }

    return true;
  });

  // Pagination logic
  const totalPages = Math.ceil(filteredActions.length / itemsPerPage);
  const startIndex = (currentPage - 1) * itemsPerPage;
  const endIndex = startIndex + itemsPerPage;
  const paginatedActions = filteredActions.slice(startIndex, endIndex);

  const filterKey = `${dateFilter.startDate}-${dateFilter.endDate}-${searchTerm}`;
  const [lastFilterKey, setLastFilterKey] = useState(filterKey);

  // Reset page when filters change
  if (lastFilterKey !== filterKey) {
    setLastFilterKey(filterKey);
    setCurrentPage(1);
  }

  if (!open) return null;

  return (
    <Dialog open title="Recent Actions" onDismiss={onClose} size="xl" bodyClassName="p-0">
      {/* Date Filter */}
      <div className="grid grid-cols-1 gap-3 border-b border-gray-200 px-5 py-4 sm:grid-cols-[1fr_1fr_auto] sm:items-end">
        <div>
          <label htmlFor="hr-ra-start" className={LABEL}>Start date</label>
          <input
            id="hr-ra-start"
            type="date"
            value={dateFilter.startDate}
            onChange={(e) => setDateFilter({ ...dateFilter, startDate: e.target.value })}
            className={INPUT}
          />
        </div>
        <div>
          <label htmlFor="hr-ra-end" className={LABEL}>End date</label>
          <input
            id="hr-ra-end"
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
          <label htmlFor="hr-ra-search" className={LABEL}>Search employee name</label>
          <input
            id="hr-ra-search"
            type="text"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            placeholder="Search by employee name…"
            className={INPUT}
          />
        </div>
      </div>

      <div className="px-5 py-4">
        {filteredActions.length === 0 ? (
          <p className="py-8 text-center text-sm text-gray-500">No recent actions found.</p>
        ) : (
          <div className="space-y-4">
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
                      <tr key={`${a.id}-${idx}`}>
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
            </div>

            {/* Pagination Controls */}
            {totalPages > 1 && (
              <div className="flex flex-wrap items-center justify-between gap-3">
                <span className="text-sm tabular-nums text-gray-500">
                  Showing {startIndex + 1}-{Math.min(endIndex, filteredActions.length)} of {filteredActions.length} actions
                </span>

                <div className="flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => setCurrentPage(prev => Math.max(1, prev - 1))}
                    disabled={currentPage === 1}
                    className={BTN_ROW}
                  >
                    Previous
                  </button>

                  <div className="flex items-center gap-1">
                    {Array.from({ length: Math.min(5, totalPages) }, (_, i) => {
                      let pageNum;
                      if (totalPages <= 5) {
                        pageNum = i + 1;
                      } else if (currentPage <= 3) {
                        pageNum = i + 1;
                      } else if (currentPage >= totalPages - 2) {
                        pageNum = totalPages - 4 + i;
                      } else {
                        pageNum = currentPage - 2 + i;
                      }

                      return (
                        <button
                          key={pageNum}
                          type="button"
                          onClick={() => setCurrentPage(pageNum)}
                          aria-current={currentPage === pageNum ? 'page' : undefined}
                          className={`inline-flex h-8 min-w-8 items-center justify-center rounded-md border px-2 text-xs font-medium tabular-nums transition-colors duration-150 ${
                            currentPage === pageNum
                              ? 'border-blue-600/30 bg-blue-50 text-blue-600'
                              : 'border-gray-200 bg-white text-gray-800 hover:bg-gray-50'
                          }`}
                        >
                          {pageNum}
                        </button>
                      );
                    })}
                  </div>

                  <button
                    type="button"
                    onClick={() => setCurrentPage(prev => Math.min(totalPages, prev + 1))}
                    disabled={currentPage === totalPages}
                    className={BTN_ROW}
                  >
                    Next
                  </button>
                </div>
              </div>
            )}
          </div>
        )}
      </div>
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
      headerExtra={<span className="text-sm text-gray-500">HR information</span>}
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
              <label htmlFor="hr-pw-current" className={LABEL}>Current password</label>
              <input
                id="hr-pw-current"
                type="password"
                autoComplete="current-password"
                placeholder="Current password"
                value={currentPassword}
                onChange={(e) => setCurrentPassword(e.target.value)}
                className={INPUT}
              />
            </div>
            <div>
              <label htmlFor="hr-pw-new" className={LABEL}>New password</label>
              <input
                id="hr-pw-new"
                type="password"
                autoComplete="new-password"
                placeholder="New password"
                value={newPassword}
                onChange={(e) => setNewPassword(e.target.value)}
                className={INPUT}
              />
            </div>
            <div>
              <label htmlFor="hr-pw-confirm" className={LABEL}>Confirm new password</label>
              <input
                id="hr-pw-confirm"
                type="password"
                autoComplete="new-password"
                placeholder="Confirm new password"
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                className={INPUT}
              />
            </div>
          </div>

          <div className="mt-5 flex justify-end gap-2">
            <button type="button" onClick={onClose} className={BTN_SECONDARY}>Close</button>
            <button type="submit" disabled={loading} className={BTN_PRIMARY}>
              {loading && <Spinner />}
              {loading ? 'Saving…' : 'Change Password'}
            </button>
          </div>
        </form>
      </section>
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
            type="button"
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
                    <p className={isUnread ? 'font-medium' : ''}>
                      {n.message || n.title || 'Notification'}
                    </p>
                    <p className="mt-1 flex items-center gap-2 text-xs text-gray-500">
                      {n.created_at && <span>{new Date(n.created_at).toLocaleString()}</span>}
                      {n.module && <ModuleTag module={n.module} />}
                    </p>
                  </div>
                  {isUnread && (
                    <span className={BADGE_TONES.info}>Unread</span>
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

export default HRDashboard;