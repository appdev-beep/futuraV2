// src/contexts/AuthContext.jsx
// Centralized authentication context for the application.
// Provides user state, login, logout, multi-role support, and role-switching.

import { createContext, useContext, useState, useMemo, useCallback } from 'react';
import { ROLE_HIERARCHY, ROLE_REDIRECTS } from '../constants/authConstants.js';

const AuthContext = createContext(null);

// Normalize whatever roles a user object carries into a clean array.
// Supports both the new `roles` array and the legacy single `role` field.
function getUserRoles(user) {
  if (!user) return [];
  if (Array.isArray(user.roles) && user.roles.length) return user.roles;
  return user.role ? [user.role] : [];
}

// Pick the highest-privilege role from a list (drives default landing dashboard).
function pickHighestRole(roles) {
  let best = null;
  let bestLevel = -1;
  for (const r of roles) {
    const level = ROLE_HIERARCHY[r] ?? -1;
    if (level > bestLevel) {
      bestLevel = level;
      best = r;
    }
  }
  return best;
}

export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => {
    // Initialize from localStorage synchronously
    const storedUser = localStorage.getItem('user');
    if (storedUser) {
      try {
        return JSON.parse(storedUser);
      } catch {
        localStorage.removeItem('user');
        return null;
      }
    }
    return null;
  });

  const [token, setToken] = useState(() => {
    return localStorage.getItem('token') || null;
  });

  // The role the user is currently "acting as". A user with multiple roles can
  // switch between them; this drives which dashboard/context they see.
  const [activeRole, setActiveRoleState] = useState(() => {
    const stored = localStorage.getItem('activeRole');
    if (stored) return stored;
    const storedUser = localStorage.getItem('user');
    if (storedUser) {
      try {
        const u = JSON.parse(storedUser);
        return pickHighestRole(getUserRoles(u));
      } catch {
        return null;
      }
    }
    return null;
  });

  const [loading] = useState(false);

  // Login function - stores user, token, and sets the initial active role
  const login = useCallback((userData, authToken) => {
    const roles = getUserRoles(userData);
    const initialRole = pickHighestRole(roles);

    localStorage.setItem('user', JSON.stringify(userData));
    localStorage.setItem('token', authToken);
    if (initialRole) localStorage.setItem('activeRole', initialRole);

    setUser(userData);
    setToken(authToken);
    setActiveRoleState(initialRole);
  }, []);

  // Logout function - clears all auth state
  const logout = useCallback((navigate) => {
    localStorage.removeItem('user');
    localStorage.removeItem('token');
    localStorage.removeItem('activeRole');
    setUser(null);
    setToken(null);
    setActiveRoleState(null);

    if (navigate) navigate('/login', { replace: true });
  }, []);

  // All roles the current user holds.
  const roles = useMemo(() => getUserRoles(user), [user]);

  // Switch the active role (only allowed to roles the user actually has).
  const setActiveRole = useCallback((role, navigate) => {
    if (!roles.includes(role)) return;
    localStorage.setItem('activeRole', role);
    setActiveRoleState(role);
    if (navigate) {
      navigate(ROLE_REDIRECTS[role] || '/', { replace: true });
    }
  }, [roles]);

  // Check if user is authenticated
  const isAuthenticated = useMemo(() => {
    return !!user && !!token;
  }, [user, token]);

  // Whether the user holds more than one role (controls showing the switcher).
  const hasMultipleRoles = useMemo(() => roles.length > 1, [roles]);

  // Check if user has a specific role (checks ALL of the user's roles).
  const hasRole = useCallback((role) => {
    if (!user) return false;
    if (Array.isArray(role)) {
      return role.some((r) => roles.includes(r));
    }
    return roles.includes(role);
  }, [user, roles]);

  // Check if user has at least a minimum role level (uses highest role held).
  const hasMinRole = useCallback((minRole) => {
    if (!user) return false;
    const highest = pickHighestRole(roles);
    const userLevel = ROLE_HIERARCHY[highest] ?? -1;
    const minLevel = ROLE_HIERARCHY[minRole] ?? 999;
    return userLevel >= minLevel;
  }, [user, roles]);

  // Get redirect path for the current ACTIVE role (falls back to highest).
  const getRedirectPath = useCallback(() => {
    if (!user) return '/login';
    const role = activeRole || pickHighestRole(roles);
    return ROLE_REDIRECTS[role] || '/';
  }, [user, activeRole, roles]);

  // Check if user has any supervisor-type role (can manage employees)
  const isSupervisorRole = useMemo(() => {
    if (!user) return false;
    return roles.some((r) => ['Supervisor', 'AM', 'Manager', 'HR', 'Admin'].includes(r));
  }, [user, roles]);

  const value = useMemo(() => ({
    user,
    token,
    loading,
    roles,
    activeRole,
    hasMultipleRoles,
    isAuthenticated,
    isSupervisorRole,
    login,
    logout,
    setActiveRole,
    hasRole,
    hasMinRole,
    getRedirectPath,
  }), [user, token, loading, roles, activeRole, hasMultipleRoles, isAuthenticated, isSupervisorRole, login, logout, setActiveRole, hasRole, hasMinRole, getRedirectPath]);

  return (
    <AuthContext.Provider value={value}>
      {children}
    </AuthContext.Provider>
  );
}

export default AuthContext;
export function useAuth() {
  return useContext(AuthContext);
}
