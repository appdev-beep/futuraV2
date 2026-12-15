// src/components/dashboardStyles.js
// Shared class strings for the role dashboards (Employee, Supervisor, Manager/AM, HR).
// Colors come from the FUTURA tokens in index.css (brand, navy, canvas, ink, muted, line).
// Blue is reserved for: the wordmark, the active nav item, page titles, primary buttons and unread counts.

const FOCUS = 'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand';

export const BTN_PRIMARY =
  `inline-flex h-9 items-center justify-center gap-2 rounded-md bg-brand px-4 text-sm font-medium text-white ` +
  `transition-colors duration-150 hover:bg-brand-hover disabled:cursor-not-allowed disabled:opacity-50 ${FOCUS}`;

export const BTN_SECONDARY =
  `inline-flex h-9 items-center justify-center gap-2 rounded-md border border-line bg-white px-4 text-sm font-medium text-ink ` +
  `transition-colors duration-150 hover:bg-slate-50 disabled:cursor-not-allowed disabled:opacity-50 ${FOCUS}`;

export const BTN_DANGER =
  `inline-flex h-9 items-center justify-center gap-2 rounded-md bg-red-600 px-4 text-sm font-medium text-white ` +
  `transition-colors duration-150 hover:bg-red-700 disabled:cursor-not-allowed disabled:opacity-50 ${FOCUS}`;

// Compact buttons for table rows.
export const BTN_ROW =
  `inline-flex h-8 items-center justify-center gap-1.5 rounded-md border border-line bg-white px-3 text-xs font-medium text-ink ` +
  `transition-colors duration-150 hover:border-brand/40 hover:text-brand disabled:cursor-not-allowed disabled:opacity-50 ${FOCUS}`;

export const BTN_ROW_DANGER =
  `inline-flex h-8 items-center justify-center gap-1.5 rounded-md border border-line bg-white px-3 text-xs font-medium text-red-600 ` +
  `transition-colors duration-150 hover:border-red-300 hover:bg-red-50 disabled:cursor-not-allowed disabled:opacity-50 ${FOCUS}`;

export const BTN_LINK =
  'rounded px-1.5 py-1 text-xs font-medium text-brand transition-colors duration-150 hover:bg-brand-50';

export const INPUT =
  'block h-9 w-full rounded-md border border-slate-300 bg-white px-3 text-sm text-ink placeholder:text-slate-400 ' +
  'transition-colors duration-150 hover:border-slate-400 focus:border-brand focus:outline-none focus:ring-3 focus:ring-brand/15 ' +
  'disabled:cursor-not-allowed disabled:bg-slate-50 disabled:text-slate-500';

export const SELECT = `${INPUT} pr-8`;

export const LABEL = 'mb-1.5 block text-xs font-medium text-slate-600';

export const CARD = 'rounded-lg border border-line bg-white';

// Outer wrapper for a table; put an `overflow-x-auto` div inside it.
export const TABLE_WRAP = 'overflow-hidden rounded-lg border border-line bg-white';
export const TABLE = 'min-w-full divide-y divide-line text-sm';
export const THEAD = 'bg-slate-50';
export const TBODY = 'divide-y divide-slate-100 bg-white';
export const TR = 'transition-colors duration-150 hover:bg-slate-50';

export const BADGE = 'inline-flex items-center rounded-md bg-slate-100 px-2 py-0.5 text-xs font-medium text-slate-700';

// Soft status tints, only where the state itself carries meaning.
export const BADGE_TONES = {
  neutral: BADGE,
  info: 'inline-flex items-center rounded-md bg-brand-50 px-2 py-0.5 text-xs font-medium text-brand',
  success: 'inline-flex items-center rounded-md bg-emerald-50 px-2 py-0.5 text-xs font-medium text-emerald-700',
  warning: 'inline-flex items-center rounded-md bg-amber-50 px-2 py-0.5 text-xs font-medium text-amber-700',
  danger: 'inline-flex items-center rounded-md bg-red-50 px-2 py-0.5 text-xs font-medium text-red-700',
};

export const ALERT_ERROR = 'rounded-md border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700';
export const ALERT_SUCCESS = 'rounded-md border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-700';

export const PAGE_TITLE = 'text-lg font-bold leading-tight tracking-tight text-brand sm:text-xl';
export const SECTION_TITLE = 'text-lg font-semibold text-ink';
export const SUBSECTION_TITLE = 'text-base font-semibold text-ink';

/** Logout on the blue sidebar used by the Supervisor, Manager/AM and HR dashboards. */
export const LOGOUT_BUTTON_BLUE =
  'flex w-full items-center gap-3 rounded-md border border-blue-700 px-3 py-2 text-sm font-medium text-blue-100 ' +
  'transition-colors duration-150 hover:border-red-500 hover:bg-red-600 hover:text-white ' +
  'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white';

export const LOGOUT_BUTTON =
  'flex w-full items-center gap-3 rounded-md border border-line px-3 py-2 text-sm font-medium text-slate-600 ' +
  'transition-colors duration-150 hover:border-red-200 hover:bg-red-50 hover:text-red-600 ' +
  'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-red-500';

// Right-hand Notifications / Recent Actions column: shown from xl up; below that the
// header shortcuts (PanelShortcuts) open the full-list modals instead.
export const RIGHT_PANEL = 'hidden w-72 shrink-0 flex-col border-l border-line bg-white xl:flex';

export function navItemClass(active, tone = 'light') {
  if (tone === 'blue') {
    return (
      `flex w-full items-center gap-2.5 rounded-md px-3 py-2 text-left text-sm font-medium transition-colors duration-150 ${FOCUS} ` +
      (active ? 'bg-blue-700 text-white' : 'text-blue-100 hover:bg-blue-800 hover:text-white')
    );
  }
  return (
    `flex w-full items-center gap-2.5 rounded-md px-3 py-2 text-left text-sm font-medium transition-colors duration-150 ${FOCUS} ` +
    (active ? 'bg-brand-50 text-brand' : 'text-slate-600 hover:bg-slate-50 hover:text-ink')
  );
}

export function notificationItemClass(isUnread) {
  return (
    'w-full rounded-md px-3 py-2.5 text-left text-sm transition-colors duration-150 hover:bg-slate-50 ' +
    (isUnread ? 'text-ink' : 'text-slate-600')
  );
}

// Picks a badge tint from a workflow status code (e.g. APPROVED, RETURNED, PENDING_EMPLOYEE).
export function statusBadgeClass(status) {
  const s = String(status || '').toUpperCase();
  if (/(APPROVED|COMPLETED|ACKNOWLEDGED|AGREED)/.test(s)) return BADGE_TONES.success;
  if (/(RETURNED|REJECTED|DECLINED|DISAGREE|CANCEL)/.test(s)) return BADGE_TONES.danger;
  return BADGE_TONES.neutral;
}
