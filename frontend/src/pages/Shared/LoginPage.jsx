// src/pages/Shared/LoginPage.jsx
import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { EyeIcon, EyeSlashIcon, XMarkIcon } from '@heroicons/react/24/outline';
import { useAuth } from '../../contexts/AuthContext';

const INPUT_CLASS =
  'block h-10 w-full rounded-md border border-slate-300 bg-white px-3 text-base text-slate-900 ' +
  'placeholder:text-slate-400 transition-colors duration-150 hover:border-slate-400 ' +
  'focus:border-blue-700 focus:outline-none focus:ring-3 focus:ring-blue-700/15 ' +
  'disabled:cursor-not-allowed disabled:bg-slate-50 disabled:text-slate-500 sm:text-sm';

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL;

// Map roles to where they should land after login
const ROLE_REDIRECTS = {
  Admin: '/admin/users/create',
  Supervisor: '/supervisor',
  AM: '/am',
  Manager: '/manager',
  HR: '/hr',
  Employee: '/employee',
};

// Highest-privilege first. The user lands on their highest-access dashboard and
// can switch to their other roles from there.
const ROLE_PRIORITY = ['Admin', 'HR', 'Manager', 'AM', 'Supervisor', 'Employee'];

function pickHighestRole(roles) {
  for (const r of ROLE_PRIORITY) {
    if (roles.includes(r)) return r;
  }
  return roles[0];
}

function LoginPage() {
  const navigate = useNavigate(); // ✅ added
  const { login } = useAuth();

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const [showEnvToast, setShowEnvToast] = useState(true);

  // Environment notice: shown on arrival, dismisses itself after a few seconds.
  useEffect(() => {
    const t = setTimeout(() => setShowEnvToast(false), 6000);
    return () => clearTimeout(t);
  }, []);

  async function handleSubmit(e) {
    e.preventDefault();
    setError('');
    setSubmitting(true);

    try {
      const res = await fetch(`${API_BASE_URL}/api/auth/login`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email, password })
      });

      if (!res.ok) {
        let errMsg = 'Login failed';
        try {
          const err = await res.json();
          errMsg = err.message || errMsg;
        } catch {}
        throw new Error(errMsg);
      }

      const data = await res.json();

      // Save user + token + initial active role through the auth context
      // (keeps localStorage and context state in sync).
      login(data.user, data.token);

      // A user may hold several roles; land them on their highest-access view.
      const roles = (Array.isArray(data.user.roles) && data.user.roles.length)
        ? data.user.roles
        : [data.user.role];
      const landingRole = pickHighestRole(roles);
      const redirectTo = ROLE_REDIRECTS[landingRole] || '/';

      // ✅ FIXED: use React Router instead of window.location
      navigate(redirectTo, { replace: true });

    } catch (err) {
      setError(err.message);
      console.error('LOGIN: catch error', err);
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <main className="flex min-h-dvh flex-col items-center justify-center bg-slate-50 px-4 py-12">
      <div className="w-full max-w-[400px]">
        <p className="mb-8 text-center text-3xl font-semibold tracking-tight text-blue-700 sm:text-4xl">
          Futura
        </p>

        <div className="rounded-lg border border-slate-200 bg-white px-6 py-7 sm:px-8 sm:py-8">
          <div className="mb-6">
            <h1 className="text-xl font-semibold text-slate-900">Sign in</h1>
            <p className="mt-1 text-sm text-slate-600">Use your work email and password.</p>
          </div>

          {error && (
            <div
              role="alert"
              className="mb-5 rounded-md border border-red-200 bg-red-50 px-3 py-2.5 text-sm text-red-700"
            >
              {error}
            </div>
          )}

          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label htmlFor="login-email" className="mb-1.5 block text-sm font-medium text-slate-700">
                Email
              </label>
              <input
                id="login-email"
                name="email"
                type="email"
                autoComplete="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                className={INPUT_CLASS}
                placeholder="name@company.com"
                disabled={submitting}
                required
              />
            </div>

            <div>
              <label htmlFor="login-password" className="mb-1.5 block text-sm font-medium text-slate-700">
                Password
              </label>
              <div className="relative">
                <input
                  id="login-password"
                  name="password"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="current-password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  className={`${INPUT_CLASS} pr-10`}
                  disabled={submitting}
                  required
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((v) => !v)}
                  aria-label={showPassword ? 'Hide password' : 'Show password'}
                  aria-pressed={showPassword}
                  disabled={submitting}
                  className="absolute inset-y-0 right-0 flex w-10 items-center justify-center rounded-r-md text-slate-400 transition-colors hover:text-slate-600 focus-visible:text-slate-700 focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-blue-700 disabled:pointer-events-none"
                >
                  {showPassword
                    ? <EyeSlashIcon className="h-[18px] w-[18px]" aria-hidden="true" />
                    : <EyeIcon className="h-[18px] w-[18px]" aria-hidden="true" />}
                </button>
              </div>
            </div>

            <button
              type="submit"
              disabled={submitting}
              className="mt-2 inline-flex h-10 w-full items-center justify-center gap-2 rounded-md bg-blue-700 px-4 text-sm font-medium text-white transition-colors duration-150 hover:bg-blue-800 active:bg-blue-900 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-700 disabled:cursor-not-allowed disabled:bg-blue-700/60"
            >
              {submitting && (
                <svg className="h-4 w-4 animate-spin motion-reduce:animate-none" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                  <circle cx="12" cy="12" r="9" stroke="currentColor" strokeOpacity="0.3" strokeWidth="2.5" />
                  <path d="M21 12a9 9 0 0 0-9-9" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" />
                </svg>
              )}
              {submitting ? 'Signing in…' : 'Sign in'}
            </button>
          </form>
        </div>

        <p className="mt-6 text-center text-xs text-slate-500">
          Trouble signing in? Contact your system administrator.
        </p>
      </div>

      {showEnvToast && (
        <div
          role="status"
          className="fixed inset-x-4 bottom-4 flex items-center gap-3 rounded-md bg-slate-900 py-2.5 pl-4 pr-2 text-sm text-white shadow-lg sm:inset-x-auto sm:right-6 sm:bottom-6"
        >
          <span>You're on the <span className="font-medium">staging</span> environment.</span>
          <button
            type="button"
            onClick={() => setShowEnvToast(false)}
            aria-label="Dismiss"
            className="ml-auto flex h-7 w-7 items-center justify-center rounded text-slate-400 transition-colors hover:bg-white/10 hover:text-white focus-visible:outline-2 focus-visible:outline-white"
          >
            <XMarkIcon className="h-4 w-4" aria-hidden="true" />
          </button>
        </div>
      )}
    </main>
  );
}

export default LoginPage;