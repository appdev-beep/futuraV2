// src/components/RoleSwitcher.jsx
// Lets a user who holds multiple roles switch the context they're acting in
// (e.g. Supervisor view <-> Employee view). Renders nothing for single-role users.

import { useNavigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';

const ROLE_LABELS = {
  Admin: 'Admin',
  HR: 'HR',
  Manager: 'Manager',
  AM: 'Assistant Manager',
  Supervisor: 'Supervisor',
  Employee: 'Employee',
};

export function RoleSwitcher({ className = '' }) {
  const navigate = useNavigate();
  const auth = useAuth();

  if (!auth || !auth.user) return null;
  const { roles, activeRole, hasMultipleRoles, setActiveRole } = auth;

  // Nothing to switch between for single-role users.
  if (!hasMultipleRoles) return null;

  const handleChange = (e) => {
    setActiveRole(e.target.value, navigate);
  };

  return (
    <div className={`flex items-center gap-2 ${className}`}>
      <span className="hidden text-sm text-gray-500 whitespace-nowrap sm:inline">Acting as</span>
      <select
        value={activeRole || ''}
        onChange={handleChange}
        className="max-w-28 text-sm border border-gray-300 rounded-lg px-3 py-1.5 bg-white focus:ring-2 focus:ring-blue-500 outline-none sm:max-w-none"
        title="Switch your active role"
        aria-label="Acting as"
      >
        {roles.map((r) => (
          <option key={r} value={r}>
            {ROLE_LABELS[r] || r}
          </option>
        ))}
      </select>
    </div>
  );
}

export default RoleSwitcher;
