// src/pages/Employee/EmployeeDashboard.jsx
import { useEffect, useState, useMemo } from 'react';
import { apiRequest } from '../../api/client';
import { jsPDF } from 'jspdf';
import autoTable from 'jspdf-autotable';
import {
  BellIcon,
  ArrowRightOnRectangleIcon,
  ClipboardDocumentCheckIcon,
  CheckCircleIcon,
  ClipboardDocumentListIcon,
  ChartBarIcon,
  DocumentTextIcon,
  UserCircleIcon,
  ClockIcon,
} from '@heroicons/react/24/outline';
import '../../index.css';
import '../../App.css';
import { displayStatus } from '../../utils/statusHelper';
import { RoleSwitcher } from '../../components';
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
  LOGOUT_BUTTON,
  PAGE_TITLE,
  RIGHT_PANEL,
  TABLE,
  TABLE_WRAP,
  TBODY,
  THEAD,
  TR,
  navItemClass,
  notificationItemClass,
  statusBadgeClass,
} from '../../components/dashboardStyles';

function EmployeeDashboard() {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [pendingCL, setPendingCL] = useState([]);
  const [clHistory, setClHistory] = useState([]); // includes decision fields
  const [notifications, setNotifications] = useState([]);
  const [recentActions, setRecentActions] = useState([]);
  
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

  const [showProfileModal, setShowProfileModal] = useState(false);
  const [profileLoading, setProfileLoading] = useState(false);
  const [profileDetails, setProfileDetails] = useState(null);
  const [selectedCL, _setSelectedCL] = useState(null);
  const [selectedCLLoading, _setSelectedCLLoading] = useState(false);
  const [notificationFilter, setNotificationFilter] = useState('ALL');
  const [recentActionFilter, setRecentActionFilter] = useState('ALL');

  const [activeView, setActiveView] = useState('pending'); // 'pending' or 'history'
  const [, setActiveModule] = useState('CL'); // 'CL' or 'IDP' (we only need the setter)
  const [currentCompetencies, setCurrentCompetencies] = useState(null);
  const [approvedCompetencies, setApprovedCompetencies] = useState(null);
  const [competenciesLoading, setCompetenciesLoading] = useState(false);
  const [showFullNotifications, setShowFullNotifications] = useState(false);
  const [showFullRecentActions, setShowFullRecentActions] = useState(false);
  const [employeeIDPs, setEmployeeIDPs] = useState([]);
  const [navOpen, setNavOpen] = useState(false); // mobile/tablet nav drawer

  // Auth check – must be logged in and Employee
  useEffect(() => {
    const storedUser = localStorage.getItem('user');
    if (!storedUser) {
      window.location.href = '/futura/login';
      return;
    }

    const parsed = JSON.parse(storedUser);

    // Multi-role aware: allow if the user HOLDS the Employee role.
    const myRoles = Array.isArray(parsed.roles) && parsed.roles.length ? parsed.roles : [parsed.role];
    if (!myRoles.includes('Employee')) {
      window.location.href = '/';
      return;
    }

    setUser(parsed);
  }, []);

  // Load pending CLs + full history for this employee
  useEffect(() => {
    if (!user) return;

    async function loadDashboard() {
      setLoading(true);
      setError('');

      try {
        const [pendingData, historyData] = await Promise.all([
          apiRequest('/api/cl/employee/pending', { method: 'GET' }),
          apiRequest('/api/cl/employee/my/history', { method: 'GET' }),
        ]);

        setPendingCL(pendingData || []);
        setClHistory(historyData || []);
      } catch (err) {
        console.error(err);
        setError(
          'Failed to load your dashboard data. Please check /api/cl/employee/pending and /api/cl/employee/my/history routes.'
        );
      } finally {
        setLoading(false);
      }
    }

    // Kick off dashboard load
    loadDashboard();
  }, [user]);

  // ==========================
  // LOAD NOTIFICATIONS
  // ==========================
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

  // ==========================
  // LOAD RECENT ACTIONS
  // ==========================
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
  }, [user]);

  // Load competencies for employee and split into current (in-flow) and approved
  useEffect(() => {
    if (!user) return;

    async function loadCompetencies() {
      setCompetenciesLoading(true);
      try {
        // Employees fetch their own competencies via a dedicated endpoint to avoid role checks
        const data = await apiRequest(`/api/cl/employee/my/competencies`, { method: 'GET' });
        const all = data?.competencies || [];

        // Determine approved items from API
        const approvedFromApi = all.filter((c) => {
          const s = String(c.status || c.approval_status || '').toLowerCase();
          if (s.includes('approved')) return true;
          if (c.approved === true) return true;
          if (c.approved_at) return true;
          return false;
        });

        // Determine current/in-flow items from API (not approved)
        const currentFromApi = all.filter((c) => !approvedFromApi.includes(c));

        // Also derive competencies from CL history by fetching CL details
        const clHistorySource = Array.isArray(clHistory) ? clHistory : [];
        const clToFetch = clHistorySource.slice(0, 25); // limit to recent 25 CLs to avoid too many requests
        const clDetails = await Promise.all(
          clToFetch.map(async (cl) => {
            try {
              const d = await apiRequest(`/api/cl/${cl.id}`);
              return { header: cl, details: d };
            } catch {
              return { header: cl, details: null };
            }
          })
        );

        const currentFromCLs = [];
        const approvedFromCLs = [];

        for (const pair of clDetails) {
          const cl = pair.header;
          const d = pair.details;
          const s = String(cl.status || '').toLowerCase();
          const items = (d && Array.isArray(d.items)) ? d.items : [];

          if (s.includes('approved')) {
            for (const it of items) {
              approvedFromCLs.push({
                id: it.competency_id || it.id || null,
                competency_name: it.competency_name || it.name || it.competency || null,
                approved_level: it.assigned_level || it.approved_level || it.mplr || null,
                approved_at: cl.approved_at || cl.updated_at || cl.decision_at || null,
                notes: it.justification || it.description || it.notes || null,
              });
            }
          } else {
            for (const it of items) {
              currentFromCLs.push({
                id: it.competency_id || it.id || null,
                competency_name: it.competency_name || it.name || it.competency || null,
                current_level: it.current_level || it.assigned_level || it.mplr || null,
                suggested_level: it.suggested_level || it.mplr || null,
                notes: it.justification || it.description || it.notes || null,
              });
            }
          }
        }

        // Merge API + CL-derived lists and dedupe by competency_name or id
        const keyFor = (c) => (c.id ? String(c.id) : (c.competency_name ? `name:${c.competency_name}` : JSON.stringify(c)));

        const mergedCurrent = [...currentFromApi.map(c => ({ ...c })), ...currentFromCLs];
        const seenCurrent = new Set();
        const uniqueCurrent = [];
        for (const c of mergedCurrent) {
          const k = keyFor(c);
          if (!seenCurrent.has(k)) {
            seenCurrent.add(k);
            uniqueCurrent.push(c);
          }
        }

        const mergedApproved = [...approvedFromApi.map(c => ({ ...c })), ...approvedFromCLs];
        const seenApproved = new Set();
        const uniqueApproved = [];
        for (const c of mergedApproved) {
          const k = keyFor(c);
          if (!seenApproved.has(k)) {
            seenApproved.add(k);
            uniqueApproved.push(c);
          }
        }

        setApprovedCompetencies(uniqueApproved);
        setCurrentCompetencies(uniqueCurrent);
      } catch (err) {
        console.error('Failed to load competencies:', err);
        setApprovedCompetencies([]);
        setCurrentCompetencies([]);
      } finally {
        setCompetenciesLoading(false);
      }
    }

    // Only load when user is present; keep cached between views
    loadCompetencies();
  }, [user, pendingCL, clHistory]);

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

  const filteredNotifications = useMemo(() => {
    if (notificationFilter === 'ALL') return notifications;
    return notifications.filter(n => n.module === notificationFilter);
  }, [notifications, notificationFilter]);

  const filteredRecentActions = useMemo(() => {
    if (recentActionFilter === 'ALL') return recentActions;
    return recentActions.filter(a => a.module === recentActionFilter);
  }, [recentActions, recentActionFilter]);

  function handleExportCSV(cl) {
    if (!cl || !cl.items || cl.items.length === 0) return;

    let csv = '\uFEFF'; // BOM for proper UTF-8 encoding in Excel
    csv += 'CL ID,Cycle,Status,Total Score\n';
    csv += `${cl.id},"${cl.cycle_name || cl.cycle_id || ''}",${displayStatus(cl.status)},${cl.total_score || ''}\n\n`;
    csv += 'Competency,Weight (%),Level,Score,Comments\n';

    cl.items.forEach((item) => {
      const score = ((item.weight || 0) / 100) * (item.assigned_level || 0);
      csv += `"${item.competency_name || ''}",${item.weight || 0},${item.assigned_level || ''},${score.toFixed(2)},"${(item.justification || '').replace(/"/g, '""')}"\n`;
    });

    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const link = document.createElement('a');
    link.href = URL.createObjectURL(blob);
    link.download = `CL-${cl.id}-${new Date().toISOString().split('T')[0]}.csv`;
    link.click();
  }

  function handleExportPDF(cl) {
    if (!cl || !cl.items || cl.items.length === 0) return;

    const doc = new jsPDF();
    doc.setFontSize(16);
    doc.text('Competency Leveling Form', 14, 15);

    doc.setFontSize(10);
    doc.text(`CL ID: ${cl.id}`, 14, 25);
    doc.text(`Cycle: ${cl.cycle_name || cl.cycle_id || ''}`, 14, 32);
    doc.text(`Status: ${displayStatus(cl.status)}`, 14, 39);
    doc.text(`Total Score: ${cl.total_score != null ? Number(cl.total_score).toFixed(2) : ''}`, 14, 46);

    const tableData = cl.items.map((item) => [
      item.competency_name || '',
      item.weight || 0,
      item.assigned_level || '',
      (((item.weight || 0) / 100) * (item.assigned_level || 0)).toFixed(2),
      item.justification || '',
    ]);

    autoTable(doc, {
      head: [['Competency', 'Weight (%)', 'Level', 'Score', 'Comments']],
      body: tableData,
      startY: 55,
      theme: 'grid',
      headStyles: { fillColor: [15, 23, 42], textColor: [255, 255, 255], fontStyle: 'bold' },
      bodyStyles: { textColor: [0, 0, 0] },
      alternateRowStyles: { fillColor: [241, 245, 249] },
    });

    doc.save(`CL-${cl.id}-${new Date().toISOString().split('T')[0]}.pdf`);
  }

  function goTo(url) {
    const currentPath = window.location.pathname;
    const targetPath = url.split('?')[0];
    if (currentPath === targetPath) {
      window.location.reload();
      return;
    }
    window.location.href = url;
  }

  async function openProfileModal() {
    setShowProfileModal(true);
    setProfileLoading(true);
    try {
      const data = await apiRequest(`/api/users/${user?.id}`);
      setProfileDetails(data || user);
    } catch (err) {
      console.error('Failed to load profile:', err);
      setProfileDetails(user);
    } finally {
      setProfileLoading(false);
    }
  }

  function closeProfileModal() {
    setShowProfileModal(false);
    setProfileDetails(null);
  }

  async function handleNotificationClick(n) {
    // Mark notification as read
    try {
      const token = localStorage.getItem('token');
      await fetch(`${import.meta.env.VITE_API_BASE_URL}/api/notifications/${n.id}/read`, {
        method: 'PATCH',
        headers: { Authorization: `Bearer ${token}` },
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
    const url = action.url || '/employee';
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
    const url = n?.url || '/employee';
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
    // Modal stays closed without refresh
  }

  // open profile modal when user presses View Profile
  // (uses clHistory already loaded above)

  const unreadCount = useMemo(() => {
    return (notifications || []).filter(
      (n) => String(n.status || '').toLowerCase() === 'unread'
    ).length;
  }, [notifications]);

  useEffect(() => {
    if (!user) return;
    let cancelled = false;
    async function loadEmployeeIDPs() {
      try {
        const data = await apiRequest('/api/idp/employee/my');
        if (!cancelled) setEmployeeIDPs(data || []);
      } catch (err) {
        console.error('Failed to load employee IDPs', err);
        if (!cancelled) setEmployeeIDPs([]);
      }
    }
    loadEmployeeIDPs();
    return () => { cancelled = true; };
  }, [user]);

  if (!user) {
    return null; // wait for auth check
  }

  // If you ever want only rows where employee actually acted:
  // const employeeActivity = clHistory.filter(
  //   (row) => row.employee_decision != null && row.employee_decision !== ''
  // );
  const employeeActivity = clHistory;

  return (
    <div className="flex h-screen bg-white text-ink">
      {/* LEFT SIDEBAR - Navigation */}
      <SidebarShell open={navOpen} onClose={() => setNavOpen(false)} label="Employee navigation">
        <SidebarBrand subtitle="Employee Portal" onClose={() => setNavOpen(false)} />

        <nav className="flex-1 space-y-0.5 p-3">
          <button
            data-nav-item
            onClick={() => { setActiveModule('CL'); setActiveView('pending'); }}
            aria-current={activeView === 'pending' ? 'page' : undefined}
            className={navItemClass(activeView === 'pending')}
          >
            <ClipboardDocumentListIcon className="h-[18px] w-[18px] shrink-0" aria-hidden="true" />
            <span>CL For Approval</span>
          </button>

          <button
            data-nav-item
            onClick={() => { setActiveModule('IDP'); setActiveView('idp_pending'); }}
            aria-current={activeView === 'idp_pending' ? 'page' : undefined}
            className={navItemClass(activeView === 'idp_pending')}
          >
            <DocumentTextIcon className="h-[18px] w-[18px] shrink-0" aria-hidden="true" />
            <span>IDP For Approval</span>
          </button>

          <button
            data-nav-item
            onClick={() => { setActiveModule('CL'); setActiveView('tracking'); }}
            aria-current={activeView === 'tracking' ? 'page' : undefined}
            className={navItemClass(activeView === 'tracking')}
          >
            <ChartBarIcon className="h-[18px] w-[18px] shrink-0" aria-hidden="true" />
            <span>CL & IDP Tracking</span>
          </button>
        </nav>

        <div className="border-t border-line p-3">
          <button onClick={logout} className={LOGOUT_BUTTON}>
            <ArrowRightOnRectangleIcon className="h-[18px] w-[18px] shrink-0" aria-hidden="true" />
            <span>Logout</span>
          </button>
        </div>
      </SidebarShell>

      {/* MAIN CONTENT */}
      <main className="min-w-0 flex-1 overflow-y-auto bg-white">
        {/* Top navbar */}
        <header className="sticky top-0 z-30 flex h-16 items-center justify-between gap-4 border-b border-line bg-white px-4 sm:px-6 lg:px-8">
          <div className="flex min-w-0 items-center gap-3">
            <MenuButton onClick={() => setNavOpen(true)} />
            <h1 className={`truncate ${PAGE_TITLE}`}>Employee Dashboard</h1>
          </div>

          <div className="flex shrink-0 items-center gap-2 sm:gap-3">
            <PanelShortcuts
              unreadCount={unreadCount}
              onNotifications={() => setShowFullNotifications(true)}
              onRecentActions={() => setShowFullRecentActions(true)}
            />
            <RoleSwitcher />
            <span className="hidden h-8 w-px bg-line sm:block" aria-hidden="true" />
            <button
              onClick={openProfileModal}
              title="View profile"
              aria-label={`View profile: ${user.name}, ID ${user.employee_id}`}
              className="flex items-center gap-3 rounded-md py-1 pl-1 pr-1 text-left transition-colors duration-150 hover:bg-slate-50 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand sm:pl-2"
            >
              <span className="hidden min-w-0 text-right sm:block">
                <span className="block max-w-[14rem] truncate text-sm font-medium leading-5 text-ink">{user.name}</span>
                <span className="block text-xs leading-4 text-muted">ID: {user.employee_id}</span>
              </span>
              <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-navy text-xs font-semibold text-white">
                {user && user.name ? (
                  user.name.split(' ').map(n => n[0]).slice(0, 2).join('').toUpperCase()
                ) : (
                  <UserCircleIcon className="h-5 w-5" aria-hidden="true" />
                )}
              </span>
            </button>
          </div>
        </header>

        <div className="@container px-4 py-6 sm:px-6 lg:px-8">
          {/* Dashboard Stats Cards */}
          <div className="mb-8 grid grid-cols-1 gap-4 @xl:grid-cols-3">
            <StatCard
              label="Pending CLs"
              value={pendingCL.length}
              caption="Awaiting your review"
              icon={ClipboardDocumentCheckIcon}
            />
            <StatCard
              label="Pending IDPs"
              value={employeeIDPs.filter(h => h.status === 'PENDING_EMPLOYEE').length}
              caption="Awaiting your acknowledgement"
              icon={DocumentTextIcon}
            />
            <StatCard
              label="Total History"
              value={clHistory.length + employeeIDPs.length}
              caption="CL and IDP records"
              icon={ChartBarIcon}
            />
          </div>

          {error && <div className={`mb-6 ${ALERT_ERROR}`} role="alert">{error}</div>}

          <ProfileModal
            open={showProfileModal}
            userData={profileDetails || user}
            loading={profileLoading}
            onClose={closeProfileModal}
          />

          {/* Current Competencies View */}
          {activeView === 'current' && (
            <section>
              <SectionHeader title="Current Competencies" />
              {competenciesLoading ? (
                <LoadingState label="Loading competencies…" />
              ) : (currentCompetencies && currentCompetencies.length > 0) ? (
                <div className={TABLE_WRAP}>
                  <div className="overflow-x-auto">
                    <table className={TABLE}>
                      <thead className={THEAD}>
                        <tr>
                          <Th>Competency</Th>
                          <Th>Current Level</Th>
                          <Th>Suggested MPLR</Th>
                          <Th>Notes</Th>
                        </tr>
                      </thead>
                      <tbody className={TBODY}>
                        {currentCompetencies.map((c, i) => (
                          <tr key={c.id || i} className={TR}>
                            <Td>{c.competency_name || c.name || '-'}</Td>
                            <Td>{c.current_level || c.mplr || '-'}</Td>
                            <Td>{c.suggested_level || c.mplr || '-'}</Td>
                            <Td className="text-xs text-muted">{c.notes || c.description || '-'}</Td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              ) : (
                <EmptyState title="No current competencies in flow." />
              )}
            </section>
          )}

          {/* Approved Competencies View */}
          {activeView === 'approved' && (
            <section>
              <SectionHeader title="Approved Competencies" />
              {competenciesLoading ? (
                <LoadingState label="Loading competencies…" />
              ) : (approvedCompetencies && approvedCompetencies.length > 0) ? (
                <div className={TABLE_WRAP}>
                  <div className="overflow-x-auto">
                    <table className={TABLE}>
                      <thead className={THEAD}>
                        <tr>
                          <Th>Competency</Th>
                          <Th>Approved Level</Th>
                          <Th>Approved On</Th>
                          <Th>Notes</Th>
                        </tr>
                      </thead>
                      <tbody className={TBODY}>
                        {approvedCompetencies.map((c, i) => (
                          <tr key={c.id || i} className={TR}>
                            <Td>{c.competency_name || c.name || '-'}</Td>
                            <Td>{c.approved_level || c.assigned_level || c.mplr || '-'}</Td>
                            <Td>{c.approved_at ? new Date(c.approved_at).toLocaleString() : (c.approved_on ? new Date(c.approved_on).toLocaleString() : '-')}</Td>
                            <Td className="text-xs text-muted">{c.notes || c.description || '-'}</Td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              ) : (
                <EmptyState title="No approved competencies found." />
              )}
            </section>
          )}

          {/* IDP Views (real lists) */}
          {activeView && typeof activeView === 'string' && activeView.startsWith('idp') && (
            <section>
              <SectionHeader
                title={`IDP — ${activeView === 'idp_pending' ? 'For Your Acknowledgement' : activeView === 'idp_returned' ? 'Returned to You' : activeView === 'idp_approved' ? 'Cycle Completed IDPs' : 'My IDPs'}`}
                aside={
                  <span className={BADGE}>
                    {employeeIDPs.filter(h => {
                      if (activeView === 'idp_pending') return h.status === 'PENDING_EMPLOYEE';
                      if (activeView === 'idp_returned') return h.status === 'RETURNED';
                      if (activeView === 'idp_approved') return (h.status === 'CYCLE_COMPLETED');
                      return true;
                    }).length} {activeView === 'idp_pending' ? 'Pending' : 'Total'}
                  </span>
                }
              />

              {employeeIDPs.length === 0 ? (
                <EmptyState
                  icon={DocumentTextIcon}
                  title="No IDPs found"
                  description="You don't have any IDP records yet."
                />
              ) : (
                <div className={TABLE_WRAP}>
                  <div className="overflow-x-auto">
                    <table className={TABLE}>
                      <thead className={THEAD}>
                        <tr>
                          <Th>IDP #</Th>
                          <Th>Supervisor</Th>
                          <Th>Status</Th>
                          <Th>Submitted At</Th>
                          <Th className="text-right">Actions</Th>
                        </tr>
                      </thead>
                      <tbody className={TBODY}>
                        {employeeIDPs.filter(h => {
                          if (activeView === 'idp_pending') return h.status === 'PENDING_EMPLOYEE';
                          if (activeView === 'idp_returned') return h.status === 'RETURNED';
                          if (activeView === 'idp_approved') return (h.status === 'CYCLE_COMPLETED');
                          return true;
                        }).map((h) => (
                          <tr key={h.id} className={TR}>
                            <Td className="font-medium text-ink">#{h.id}</Td>
                            <Td>{h.supervisor_name || h.supervisor_id || '-'}</Td>
                            <Td><span className={statusBadgeClass(h.status)}>{displayStatus(h.status)}</span></Td>
                            <Td className="whitespace-nowrap text-muted">
                              {h.created_at ? new Date(h.created_at).toLocaleString() : '-'}
                            </Td>
                            <Td className="text-right">
                              <button
                                type="button"
                                onClick={() => goTo(`/futura/employee/idp/${h.id}?viewOnly=true`)}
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
              )}
            </section>
          )}

          {activeView === 'pending' && (
            <section>
              <SectionHeader
                title="Pending Competency Leveling Review"
                aside={!loading && <span className={BADGE}>{pendingCL.length} Pending</span>}
              />
              {loading ? (
                <div className={CARD}><LoadingState label="Loading dashboard…" /></div>
              ) : pendingCL.length === 0 ? (
                <EmptyState
                  icon={CheckCircleIcon}
                  title="All caught up"
                  description="No pending competency leveling forms for your review."
                />
              ) : (
                <div className={TABLE_WRAP}>
                  <div className="overflow-x-auto">
                    <table className={TABLE}>
                      <thead className={THEAD}>
                        <tr>
                          <Th>Supervisor</Th>
                          <Th>Department</Th>
                          <Th>Submitted At</Th>
                          <Th>Status</Th>
                          <Th className="text-right">Actions</Th>
                        </tr>
                      </thead>
                      <tbody className={TBODY}>
                        {pendingCL.map((item) => (
                          <tr key={item.id} className={TR}>
                            <Td className="font-medium text-ink">{item.supervisor_name}</Td>
                            <Td>{item.department_name}</Td>
                            <Td className="whitespace-nowrap text-muted">
                              {item.created_at ? new Date(item.created_at).toLocaleString() : '-'}
                            </Td>
                            <Td><span className={statusBadgeClass(item.status)}>{displayStatus(item.status)}</span></Td>
                            <Td className="text-right">
                              <button
                                type="button"
                                onClick={() => goTo(`/futura/cl/employee/review/${item.id}`)}
                                className={BTN_ROW}
                              >
                                Review
                              </button>
                            </Td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              )}
            </section>
          )}

          {activeView === 'history' && (
            <section>
              <SectionHeader title="My Competency Leveling Activity" />
              {selectedCLLoading ? (
                <LoadingState label="Loading CL details…" />
              ) : selectedCL ? (
                <div className="space-y-6">
                  <SectionHeader
                    as="h3"
                    className=""
                    title="CL Basic Information"
                    aside={
                      <div className="flex gap-2">
                        <button onClick={() => handleExportCSV(selectedCL)} className={BTN_ROW}>Export CSV</button>
                        <button onClick={() => handleExportPDF(selectedCL)} className={BTN_ROW}>Export PDF</button>
                      </div>
                    }
                  />

                  <dl className={`${CARD} grid grid-cols-1 gap-x-6 gap-y-3 p-4 text-sm md:grid-cols-2`}>
                    <div className="flex gap-2"><dt className="text-muted">CL ID:</dt><dd className="font-medium text-ink">{selectedCL.id}</dd></div>
                    <div className="flex gap-2"><dt className="text-muted">Cycle:</dt><dd className="font-medium text-ink">{selectedCL.cycle_name || selectedCL.cycle_id || ''}</dd></div>
                    <div className="flex gap-2"><dt className="text-muted">Status:</dt><dd className="font-medium text-ink">{displayStatus(selectedCL.status)}</dd></div>
                    <div className="flex gap-2"><dt className="text-muted">Total Score:</dt><dd className="font-medium text-ink">{selectedCL.total_score != null ? Number(selectedCL.total_score).toFixed(2) : ''}</dd></div>
                  </dl>

                  {selectedCL.items && selectedCL.items.length > 0 && (
                    <div className={TABLE_WRAP}>
                      <h4 className="border-b border-line px-4 py-3 text-sm font-semibold text-ink">Competency Assessment Items</h4>
                      <div className="overflow-x-auto">
                        <table className={TABLE}>
                          <thead className={THEAD}>
                            <tr>
                              <Th>Competency</Th>
                              <Th className="text-center">Weight (%)</Th>
                              <Th className="text-center">Level</Th>
                              <Th className="text-center">Score</Th>
                              <Th>Comments</Th>
                            </tr>
                          </thead>
                          <tbody className={TBODY}>
                            {selectedCL.items.map((item, idx) => (
                              <tr key={idx} className={TR}>
                                <Td className="text-ink">{item.competency_name || ''}</Td>
                                <Td className="text-center tabular-nums">{item.weight || 0}%</Td>
                                <Td className="text-center tabular-nums">{item.assigned_level || ''}</Td>
                                <Td className="text-center font-medium tabular-nums text-ink">{((item.weight/100) * item.assigned_level).toFixed(2)}</Td>
                                <Td className="text-xs">{item.justification || ''}</Td>
                              </tr>
                            ))}
                          </tbody>
                        </table>
                      </div>
                    </div>
                  )}
                </div>
              ) : employeeActivity.length === 0 ? (
                <EmptyState title="You don't have any competency leveling activity yet." />
              ) : (
                <div className={TABLE_WRAP}>
                  <div className="overflow-x-auto">
                    <table className={TABLE}>
                      <thead className={THEAD}>
                        <tr>
                          <Th>CL ID</Th>
                          <Th>Cycle</Th>
                          <Th>Status</Th>
                          <Th>Employee Decision</Th>
                          <Th>Employee Decided At</Th>
                          <Th>Total Score</Th>
                        </tr>
                      </thead>
                      <tbody className={TBODY}>
                        {employeeActivity.map((cl) => (
                          <tr key={cl.id} className={TR}>
                            <Td>{cl.id}</Td>
                            <Td>{cl.cycle_name || cl.cycle_id || '-'}</Td>
                            <Td>{displayStatus(cl.status) || '-'}</Td>
                            <Td>{cl.employee_decision || '-'}</Td>
                            <Td>{cl.employee_decided_at ? new Date(cl.employee_decided_at).toLocaleString() : '-'}</Td>
                            <Td className="tabular-nums">{cl.total_score != null ? cl.total_score : '-'}</Td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              )}
            </section>
          )}

          {activeView === 'tracking' && (
            <section>
              <SectionHeader
                className="mb-6"
                title="CL & IDP Tracking"
                description="View all your competency leveling and IDP records"
              />

              <div className="mb-8">
                <SectionHeader
                  as="h3"
                  className="mb-3"
                  title="All CLs"
                  aside={!loading && <span className={BADGE}>{clHistory.length} Total</span>}
                />
                {loading ? (
                  <div className={CARD}><LoadingState label="Loading records…" /></div>
                ) : clHistory && clHistory.length > 0 ? (
                  <div className={TABLE_WRAP}>
                    <div className="overflow-x-auto">
                      <table className={TABLE}>
                        <thead className={THEAD}>
                          <tr>
                            <Th>CL #</Th>
                            <Th>Cycle</Th>
                            <Th>Status</Th>
                            <Th>Submitted</Th>
                            <Th className="text-right">Actions</Th>
                          </tr>
                        </thead>
                        <tbody className={TBODY}>
                          {clHistory.map(cl => (
                            <tr key={cl.id} className={TR}>
                              <Td className="font-medium text-ink">#{cl.id}</Td>
                              <Td>{cl.cycle_name || cl.cycle_id || '-'}</Td>
                              <Td><span className={statusBadgeClass(cl.status)}>{displayStatus(cl.status)}</span></Td>
                              <Td className="whitespace-nowrap text-muted">
                                {cl.created_at ? new Date(cl.created_at).toLocaleString() : '-'}
                              </Td>
                              <Td className="text-right">
                                <button
                                  onClick={() => goTo(`/futura/cl/employee/review/${cl.id}`)}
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
                ) : (
                  <EmptyState
                    icon={ClipboardDocumentCheckIcon}
                    title="No CL records yet"
                    description="Your competency leveling records will appear here."
                  />
                )}
              </div>

              <div>
                <SectionHeader
                  as="h3"
                  className="mb-3"
                  title="All IDPs"
                  aside={<span className={BADGE}>{employeeIDPs.length} Total</span>}
                />
                {employeeIDPs && employeeIDPs.length > 0 ? (
                  <div className={TABLE_WRAP}>
                    <div className="overflow-x-auto">
                      <table className={TABLE}>
                        <thead className={THEAD}>
                          <tr>
                            <Th>IDP #</Th>
                            <Th>Supervisor</Th>
                            <Th>Status</Th>
                            <Th>Submitted</Th>
                            <Th className="text-right">Actions</Th>
                          </tr>
                        </thead>
                        <tbody className={TBODY}>
                          {employeeIDPs.map(h => (
                            <tr key={h.id} className={TR}>
                              <Td className="font-medium text-ink">#{h.id}</Td>
                              <Td>{h.supervisor_name || h.supervisor_id || '-'}</Td>
                              <Td><span className={statusBadgeClass(h.status)}>{displayStatus(h.status)}</span></Td>
                              <Td className="whitespace-nowrap text-muted">
                                {h.created_at ? new Date(h.created_at).toLocaleString() : '-'}
                              </Td>
                              <Td className="text-right">
                                <button
                                  onClick={() => goTo(`/futura/employee/idp/${h.id}`)}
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
                ) : (
                  <EmptyState
                    icon={DocumentTextIcon}
                    title="No IDP records yet"
                    description="Your individual development plan records will appear here."
                  />
                )}
              </div>
            </section>
          )}
        </div>
      </main>

      {/* RIGHT SIDEBAR - Notifications & Recent Actions */}
      <aside className={RIGHT_PANEL}>
        <div className="flex min-h-0 flex-col" style={{ height: '50%' }}>
          <div className="border-b border-line px-4 pb-3 pt-4">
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
            {filteredNotifications.length === 0 ? (
              <p className="px-2 py-6 text-center text-sm text-muted">No notifications.</p>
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
                        className={`mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full ${isUnread ? 'bg-brand' : 'bg-transparent'}`}
                        aria-label={isUnread ? 'Unread' : undefined}
                      />
                      <p className={`flex-1 whitespace-pre-wrap ${isUnread ? 'font-medium' : ''}`}>
                        {n.message || n.title || 'Notification'}
                      </p>
                      <ModuleTag module={n.module} />
                    </div>
                    {n.created_at && (
                      <p className="mt-1 pl-3.5 text-[11px] text-muted">
                        {new Date(n.created_at).toLocaleString()}
                      </p>
                    )}
                  </button>
                );
              })
            )}
          </div>
        </div>

        <div className="border-t border-line" />

        <div className="flex min-h-0 flex-col" style={{ height: '50%' }}>
          <div className="border-b border-line px-4 pb-3 pt-4">
            <PanelHeader
              icon={ClockIcon}
              title="Recent Actions"
              count={filteredRecentActions.length}
              onExpand={() => setShowFullRecentActions(true)}
            />
            <FilterTabs value={recentActionFilter} onChange={setRecentActionFilter} />
          </div>

          <div className="no-scrollbar flex-1 overflow-y-auto p-3">
            {filteredRecentActions.length === 0 ? (
              <p className="px-1 py-6 text-center text-sm text-muted">No recent actions.</p>
            ) : (
              <table className="w-full table-fixed text-xs">
                <thead className="sticky top-0 bg-white">
                  <tr className="border-b border-line">
                    <th className="px-2 py-1.5 text-left text-[11px] font-semibold uppercase tracking-wide text-muted">Action</th>
                    <th className="w-20 px-2 py-1.5 text-right text-[11px] font-semibold uppercase tracking-wide text-muted">Date</th>
                  </tr>
                </thead>
                <tbody>
                  {filteredRecentActions.slice(0, 10).map((a, idx) => (
                    <tr key={`${a.id}-${idx}`} className="border-t border-slate-100 first:border-t-0">
                      <td className="px-2 py-2">
                        <div className="flex items-center gap-1.5">
                          <p className="truncate font-medium text-ink">{a.title || 'Action'}</p>
                          <ModuleTag module={a.module} />
                        </div>
                        {a.description && (
                          <p className="truncate text-[11px] text-muted">{a.description}</p>
                        )}
                      </td>
                      <td className="whitespace-nowrap px-2 py-2 text-right align-top text-muted">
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
        if (msg.includes('acknowledg') || msg.includes('acknowledged')) {
          setCanProceed(false);
          return;
        }

        if (url.includes('/cl/') || url.includes('/idp/')) {
          // attempt to detect resource id and status
          const clean = String(url).split('?')[0].split('#')[0];
          const parts = clean.split('/').filter(Boolean);
          const id = parts[parts.length - 1];
          if (!id) { setCanProceed(true); return; }
          if (url.includes('/cl/')) {
            const data = await apiRequest(`/api/cl/${id}`);
            const status = (data && data.status) ? String(data.status).toUpperCase() : '';
            setCanProceed(!['APPROVED', 'CYCLE_COMPLETED'].includes(status));
          } else if (url.includes('/idp/')) {
            const res = await apiRequest(`/api/idp/${id}`);
            const status = (res && res.header && res.header.status) ? String(res.header.status).toUpperCase() : '';
            setCanProceed(!['CYCLE_COMPLETED', 'APPROVED'].includes(status));
          } else {
            setCanProceed(true);
          }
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
          <dd className="text-ink">{notification.message || notification.title || 'No message'}</dd>
        </div>
        {notification.module && (
          <div>
            <dt className={LABEL}>Module</dt>
            <dd className="text-ink">{notification.module}</dd>
          </div>
        )}
        {notification.created_at && (
          <div>
            <dt className={LABEL}>Time</dt>
            <dd className="text-ink">{new Date(notification.created_at).toLocaleString()}</dd>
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

function FullRecentActionsModal({ open, recentActions, onActionClick, onClose }) {
  const [dateFilter, setDateFilter] = useState({ startDate: '', endDate: '' });
  const [searchTerm, setSearchTerm] = useState('');

  if (!open) return null;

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

  return (
    <Dialog open title="Recent Actions" onDismiss={onClose} size="xl" bodyClassName="p-0">
      <div className="grid grid-cols-1 gap-3 border-b border-line px-5 py-4 sm:grid-cols-[1fr_1fr_auto] sm:items-end">
        <div>
          <label htmlFor="ra-start" className={LABEL}>Start date</label>
          <input
            id="ra-start"
            type="date"
            value={dateFilter.startDate}
            onChange={(e) => setDateFilter({ ...dateFilter, startDate: e.target.value })}
            className={INPUT}
          />
        </div>
        <div>
          <label htmlFor="ra-end" className={LABEL}>End date</label>
          <input
            id="ra-end"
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
        <div className="sm:col-span-3">
          <label htmlFor="ra-search" className={LABEL}>Search</label>
          <input
            id="ra-search"
            type="text"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            placeholder="Search actions by title or description"
            className={INPUT}
          />
        </div>
      </div>

      <div className="px-5 py-4">
        {filteredActions.length === 0 ? (
          <p className="py-8 text-center text-sm text-muted">No recent actions found.</p>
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
                  {filteredActions.map((a, idx) => (
                    <tr key={`${a.id}-${idx}`}>
                      <Td className="font-medium text-ink">{a.title || 'Action'}</Td>
                      <Td>{a.description || '-'}</Td>
                      <Td className="whitespace-nowrap text-muted">
                        {a.created_at ? new Date(a.created_at).toLocaleString() : '-'}
                      </Td>
                    </tr>
                  ))}
                </tbody>
              </table>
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
          <button onClick={() => { onMarkAllRead(); }} className={BTN_LINK}>
            Mark all as read ({unreadCount})
          </button>
        )
      }
    >
      {notifications.length === 0 ? (
        <p className="py-8 text-center text-sm text-muted">No notifications found.</p>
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
                    className={`mt-1.5 h-2 w-2 shrink-0 rounded-full ${isUnread ? 'bg-brand' : 'bg-transparent'}`}
                    aria-label={isUnread ? 'Unread' : undefined}
                  />
                  <div className="min-w-0 flex-1">
                    <p className={isUnread ? 'font-medium' : ''}>{n.message || n.title || 'Notification'}</p>
                    <p className="mt-1 flex items-center gap-2 text-xs text-muted">
                      {n.created_at && <span>{new Date(n.created_at).toLocaleString()}</span>}
                      <ModuleTag module={n.module} />
                    </p>
                  </div>
                </div>
              </button>
            );
          })}
        </div>
      )}
    </Dialog>
  );
}

// Profile modal for viewing complete employee information
function ProfileModal({ open, userData, loading, onClose }) {
  const [passwordForm, setPasswordForm] = useState({
    currentPassword: '',
    newPassword: '',
    confirmPassword: ''
  });
  const [passwordLoading, setPasswordLoading] = useState(false);
  const [passwordError, setPasswordError] = useState('');
  const [passwordSuccess, setPasswordSuccess] = useState('');

  // Reset form when modal closes
  useEffect(() => {
    if (!open) {
      setPasswordForm({
        currentPassword: '',
        newPassword: '',
        confirmPassword: ''
      });
      setPasswordError('');
      setPasswordSuccess('');
    }
  }, [open]);

  const handlePasswordChange = async (e) => {
    e.preventDefault();
    setPasswordError('');
    setPasswordSuccess('');

    // Validation
    if (!passwordForm.currentPassword || !passwordForm.newPassword || !passwordForm.confirmPassword) {
      setPasswordError('All password fields are required');
      return;
    }

    if (passwordForm.newPassword.length < 6) {
      setPasswordError('New password must be at least 6 characters long');
      return;
    }

    if (passwordForm.newPassword !== passwordForm.confirmPassword) {
      setPasswordError('New passwords do not match');
      return;
    }

    if (passwordForm.currentPassword === passwordForm.newPassword) {
      setPasswordError('New password must be different from current password');
      return;
    }

    try {
      setPasswordLoading(true);

      await apiRequest('/api/users/change-password', {
        method: 'POST',
        body: JSON.stringify({
          currentPassword: passwordForm.currentPassword,
          newPassword: passwordForm.newPassword
        })
      });

      setPasswordSuccess('Password changed successfully!');
      setPasswordForm({
        currentPassword: '',
        newPassword: '',
        confirmPassword: ''
      });

      // Auto close success message after 3 seconds
      setTimeout(() => {
        setPasswordSuccess('');
      }, 3000);

    } catch (error) {
      setPasswordError(error.message || 'Failed to change password');
    } finally {
      setPasswordLoading(false);
    }
  };

  if (!open) return null;

  const profileRows = [
    ['Name', userData?.name],
    ['Employee ID', userData?.employee_id],
    ['Email', userData?.email],
    ['Position', userData?.position_title],
    ['Department', userData?.department_name],
    ['Supervisor', userData?.supervisor_name],
    ['Manager', userData?.manager_name],
    ['Assistant Manager', userData?.am_name],
  ];

  return (
    <Dialog open title="Employee Profile" onDismiss={onClose} size="lg" bodyClassName="p-0">
      {loading ? (
        <LoadingState label="Loading profile…" />
      ) : (
        <>
          <section className="px-5 py-5">
            <h4 className="mb-3 text-sm font-semibold text-ink">Basic Information</h4>
            <dl className="grid grid-cols-1 gap-x-8 gap-y-3 text-sm sm:grid-cols-2">
              {profileRows.map(([label, value]) => (
                <div key={label}>
                  <dt className="text-xs text-muted">{label}</dt>
                  <dd className="mt-0.5 break-words font-medium text-ink">{value || '-'}</dd>
                </div>
              ))}
            </dl>
          </section>

          {/* Change Password Section */}
          <section className="border-t border-line px-5 py-5">
            <h4 className="mb-3 text-sm font-semibold text-ink">Change Password</h4>

            {passwordError && <div className={`mb-4 ${ALERT_ERROR}`} role="alert">{passwordError}</div>}
            {passwordSuccess && <div className={`mb-4 ${ALERT_SUCCESS}`} role="status">{passwordSuccess}</div>}

            <form onSubmit={handlePasswordChange} className="grid grid-cols-1 gap-4 sm:grid-cols-3">
              <div>
                <label htmlFor="pw-current" className={LABEL}>Current password</label>
                <input
                  id="pw-current"
                  type="password"
                  autoComplete="current-password"
                  value={passwordForm.currentPassword}
                  onChange={(e) => setPasswordForm(prev => ({ ...prev, currentPassword: e.target.value }))}
                  className={INPUT}
                  disabled={passwordLoading}
                />
              </div>

              <div>
                <label htmlFor="pw-new" className={LABEL}>New password</label>
                <input
                  id="pw-new"
                  type="password"
                  autoComplete="new-password"
                  value={passwordForm.newPassword}
                  onChange={(e) => setPasswordForm(prev => ({ ...prev, newPassword: e.target.value }))}
                  className={INPUT}
                  placeholder="Min. 6 characters"
                  disabled={passwordLoading}
                  minLength={6}
                />
              </div>

              <div>
                <label htmlFor="pw-confirm" className={LABEL}>Confirm new password</label>
                <input
                  id="pw-confirm"
                  type="password"
                  autoComplete="new-password"
                  value={passwordForm.confirmPassword}
                  onChange={(e) => setPasswordForm(prev => ({ ...prev, confirmPassword: e.target.value }))}
                  className={INPUT}
                  disabled={passwordLoading}
                />
              </div>

              <div className="flex justify-end sm:col-span-3">
                <button
                  type="submit"
                  disabled={passwordLoading || !passwordForm.currentPassword || !passwordForm.newPassword || !passwordForm.confirmPassword}
                  className={BTN_PRIMARY}
                >
                  {passwordLoading && <Spinner />}
                  {passwordLoading ? 'Changing password…' : 'Change password'}
                </button>
              </div>
            </form>
          </section>
        </>
      )}
    </Dialog>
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
      <p className="whitespace-pre-line text-sm text-slate-700">{message}</p>
    </Dialog>
  );
}

export default EmployeeDashboard;
