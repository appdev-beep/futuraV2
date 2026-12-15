// src/components/DashboardUI.jsx
// Shared building blocks for the role dashboards. Purely presentational: no data loading.
import { useEffect, useId } from 'react';
import { Bars3Icon, BellIcon, ClockIcon, XMarkIcon, ArrowsPointingOutIcon } from '@heroicons/react/24/outline';
import { SECTION_TITLE } from './dashboardStyles';

/* ---------------------------------------------------------------- layout */

/**
 * Left navigation column. Static from lg up; below lg it is an off-canvas drawer
 * opened with <MenuButton>. Clicking any element marked `data-nav-item` closes the drawer.
 */
export function SidebarShell({ open, onClose, label = 'Main navigation', tone = 'light', className = '', children }) {
  return (
    <>
      {open && (
        <div
          className="fixed inset-0 z-40 bg-slate-900/40 animate-fade-in motion-reduce:animate-none lg:hidden"
          onClick={onClose}
          aria-hidden="true"
        />
      )}
      <aside
        aria-label={label}
        onClick={(e) => {
          if (open && e.target.closest('[data-nav-item]')) onClose?.();
        }}
        className={`fixed inset-y-0 left-0 z-50 flex w-64 shrink-0 flex-col ${tone === 'blue' ? 'bg-blue-900' : 'border-r border-line bg-white'} transition-transform duration-200 ease-out motion-reduce:transition-none lg:static lg:z-auto lg:translate-x-0 ${
          open ? 'translate-x-0' : '-translate-x-full'
        } ${className}`}
      >
        {children}
      </aside>
    </>
  );
}

export function SidebarBrand({ subtitle, onClose, tone = 'light' }) {
  const blue = tone === 'blue';
  return (
    <div className={`flex h-16 shrink-0 items-center justify-between gap-3 border-b px-5 ${blue ? 'border-blue-800' : 'border-line'}`}>
      <div>
        <p className={`text-base font-bold tracking-wide ${blue ? 'text-white' : 'text-brand'}`}>FUTURA</p>
        {subtitle && <p className={`mt-0.5 text-xs ${blue ? 'text-blue-100' : 'text-muted'}`}>{subtitle}</p>}
      </div>
      {onClose && (
        <button
          type="button"
          onClick={onClose}
          aria-label="Close navigation"
          className={`flex h-8 w-8 items-center justify-center rounded-md transition-colors lg:hidden ${blue ? 'text-blue-200 hover:bg-blue-800 hover:text-white' : 'text-slate-400 hover:bg-slate-100 hover:text-ink'}`}
        >
          <XMarkIcon className="h-5 w-5" aria-hidden="true" />
        </button>
      )}
    </div>
  );
}

export function MenuButton({ onClick }) {
  return (
    <button
      type="button"
      onClick={onClick}
      aria-label="Open navigation"
      className="-ml-1.5 flex h-9 w-9 items-center justify-center rounded-md text-slate-500 transition-colors hover:bg-slate-100 hover:text-ink lg:hidden"
    >
      <Bars3Icon className="h-5 w-5" aria-hidden="true" />
    </button>
  );
}

/** Header buttons that stand in for the right-hand panel below xl. */
export function PanelShortcuts({ unreadCount = 0, onNotifications, onRecentActions }) {
  const cls =
    'relative flex h-9 w-9 items-center justify-center rounded-md border border-line bg-white text-slate-500 transition-colors duration-150 hover:text-ink';
  return (
    <div className="flex items-center gap-2 xl:hidden">
      {onNotifications && (
        <button type="button" onClick={onNotifications} className={cls} aria-label={`Notifications${unreadCount ? `, ${unreadCount} unread` : ''}`}>
          <BellIcon className="h-5 w-5" aria-hidden="true" />
          {unreadCount > 0 && (
            <span className="absolute -right-1 -top-1 min-w-4 rounded-full bg-brand px-1 text-center text-[10px] font-semibold leading-4 text-white">
              {unreadCount}
            </span>
          )}
        </button>
      )}
      {onRecentActions && (
        <button type="button" onClick={onRecentActions} className={cls} aria-label="Recent actions">
          <ClockIcon className="h-5 w-5" aria-hidden="true" />
        </button>
      )}
    </div>
  );
}

/** Heading row of a right-panel section; the whole row opens the full list. */
export function PanelHeader({ icon, title, count = 0, highlight = false, onExpand }) {
  const Icon = icon;
  return (
    <button
      type="button"
      onClick={onExpand}
      title={`Open all ${title.toLowerCase()}`}
      className="-mx-2 mb-3 flex w-[calc(100%+1rem)] items-center justify-between rounded-md px-2 py-1 text-left transition-colors duration-150 hover:bg-slate-50"
    >
      <span className="flex items-center gap-2">
        {Icon && <Icon className="h-[18px] w-[18px] text-slate-400" aria-hidden="true" />}
        <span className="text-sm font-semibold text-ink">{title}</span>
        <ArrowsPointingOutIcon className="h-3.5 w-3.5 text-slate-300" aria-hidden="true" />
      </span>
      {count > 0 && (
        <span
          className={`rounded-full px-2 py-0.5 text-[11px] font-semibold tabular-nums ${
            highlight ? 'bg-brand text-white' : 'bg-slate-100 text-slate-600'
          }`}
        >
          {count}
        </span>
      )}
    </button>
  );
}

/* ---------------------------------------------------------------- content */

/** Neutral by default; pass `gradientClass` (e.g. "from-red-400 to-red-600") for a colored card. */
export function StatCard({ label, value, caption, icon, gradientClass }) {
  const Icon = icon;
  const colored = Boolean(gradientClass);
  return (
    <div className={colored ? `rounded-lg bg-gradient-to-r p-5 text-white ${gradientClass}` : 'rounded-lg border border-line bg-white p-5'}>
      <div className="flex items-start justify-between gap-4">
        <p className={`text-sm font-medium ${colored ? 'text-white/85' : 'text-muted'}`}>{label}</p>
        {Icon && <Icon className={`h-5 w-5 shrink-0 ${colored ? 'text-white/75' : 'text-slate-400'}`} aria-hidden="true" />}
      </div>
      <p className={`mt-3 text-3xl font-semibold leading-none tabular-nums ${colored ? 'text-white' : 'text-ink'}`}>{value}</p>
      {caption && <p className={`mt-2 text-xs ${colored ? 'text-white/80' : 'text-muted'}`}>{caption}</p>}
    </div>
  );
}

export function SectionHeader({ title, description, aside, as: Tag = 'h2', className = 'mb-4' }) {
  return (
    <div className={`flex flex-wrap items-end justify-between gap-3 ${className}`}>
      <div className="min-w-0">
        <Tag className={Tag === 'h2' ? SECTION_TITLE : 'text-base font-semibold text-ink'}>{title}</Tag>
        {description && <p className="mt-1 text-sm text-muted">{description}</p>}
      </div>
      {aside}
    </div>
  );
}

export function EmptyState({ icon, title, description, className = '' }) {
  const Icon = icon;
  return (
    <div className={`rounded-lg border border-line bg-white px-6 py-12 text-center ${className}`}>
      {Icon && <Icon className="mx-auto mb-3 h-6 w-6 text-slate-400" aria-hidden="true" />}
      <p className="text-sm font-semibold text-ink">{title}</p>
      {description && <p className="mt-1 text-sm text-muted">{description}</p>}
    </div>
  );
}

export function FilterTabs({ value, onChange, options = ['ALL', 'CL', 'IDP'] }) {
  return (
    <div className="flex gap-1" role="group" aria-label="Filter by module">
      {options.map((filter) => (
        <button
          key={filter}
          type="button"
          onClick={() => onChange(filter)}
          aria-pressed={value === filter}
          className={`rounded-md px-2.5 py-1 text-xs font-semibold transition-colors duration-150 ${
            value === filter ? 'bg-brand-50 text-brand' : 'text-muted hover:bg-slate-100 hover:text-ink'
          }`}
        >
          {filter}
        </button>
      ))}
    </div>
  );
}

export function ModuleTag({ module }) {
  if (!module) return null;
  return (
    <span className="whitespace-nowrap rounded border border-line px-1.5 py-px text-[10px] font-semibold text-muted">
      {module}
    </span>
  );
}

export function Spinner({ className = 'h-4 w-4' }) {
  return (
    <svg className={`animate-spin motion-reduce:animate-none ${className}`} viewBox="0 0 24 24" fill="none" aria-hidden="true">
      <circle cx="12" cy="12" r="9" stroke="currentColor" strokeOpacity="0.25" strokeWidth="2.5" />
      <path d="M21 12a9 9 0 0 0-9-9" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" />
    </svg>
  );
}

export function LoadingState({ label = 'Loading…' }) {
  return (
    <div className="flex items-center justify-center gap-2 py-12 text-sm text-muted" role="status">
      <Spinner />
      <span>{label}</span>
    </div>
  );
}

export function Th({ children, className = '' }) {
  return (
    <th className={`px-4 py-2.5 text-left text-xs font-semibold uppercase tracking-wide text-muted ${className}`}>
      {children}
    </th>
  );
}

export function Td({ children, className = '' }) {
  return <td className={`px-4 py-3 align-middle text-sm text-slate-700 ${className}`}>{children}</td>;
}

/* ---------------------------------------------------------------- dialog */

const DIALOG_WIDTHS = {
  sm: 'max-w-md',
  md: 'max-w-lg',
  lg: 'max-w-3xl',
  xl: 'max-w-4xl',
  '2xl': 'max-w-5xl',
};

/**
 * Modal frame. Pass `onDismiss` to allow closing with the X button, Escape and a
 * backdrop click; leave it out for dialogs that must be answered with a footer button.
 */
export function Dialog({ open, title, onDismiss, size = 'sm', footer, headerExtra, bodyClassName = 'px-5 py-4', children }) {
  const titleId = useId();

  useEffect(() => {
    if (!open || !onDismiss) return undefined;
    const onKey = (e) => {
      if (e.key === 'Escape') onDismiss();
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [open, onDismiss]);

  if (!open) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
      <div
        className="absolute inset-0 bg-slate-900/40 animate-fade-in motion-reduce:animate-none"
        onClick={onDismiss}
        aria-hidden="true"
      />
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby={titleId}
        className={`relative flex max-h-[90vh] w-full ${DIALOG_WIDTHS[size] || DIALOG_WIDTHS.sm} flex-col rounded-lg border border-line bg-white shadow-xl animate-dialog-in motion-reduce:animate-none`}
      >
        <div className="flex items-center justify-between gap-4 border-b border-line px-5 py-4">
          <div className="flex min-w-0 flex-wrap items-center gap-x-4 gap-y-1">
            <h3 id={titleId} className="text-base font-semibold text-ink">{title}</h3>
            {headerExtra}
          </div>
          {onDismiss && (
            <button
              type="button"
              onClick={onDismiss}
              aria-label="Close"
              className="-mr-1.5 flex h-8 w-8 shrink-0 items-center justify-center rounded-md text-slate-400 transition-colors duration-150 hover:bg-slate-100 hover:text-ink"
            >
              <XMarkIcon className="h-5 w-5" aria-hidden="true" />
            </button>
          )}
        </div>
        <div className={`min-h-0 flex-1 overflow-y-auto ${bodyClassName}`}>{children}</div>
        {footer && <div className="flex flex-wrap justify-end gap-2 border-t border-line px-5 py-3">{footer}</div>}
      </div>
    </div>
  );
}
