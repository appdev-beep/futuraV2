// src/pages/Shared/LoginPage.jsx
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../contexts/AuthContext';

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

  async function handleSubmit(e) {
    e.preventDefault();
    setError('');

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
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-blue-50 to-indigo-100">
      <div className="bg-white rounded-lg shadow-xl p-8 w-full max-w-md">
        
        <div className="text-center mb-8">
          <h2 className="text-3xl font-bold text-gray-800 mb-2">FUTURA STAGING</h2>
          <p className="text-gray-500 text-sm">Sign in to your account</p>
        </div>

        {error && (
          <div className="mb-4 p-3 bg-red-50 border border-red-200 rounded-lg">
            <p className="text-red-600 text-sm">{error}</p>
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-5">
          
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Email
            </label>
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 outline-none"
              placeholder="Enter your email"
              required
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Password
            </label>
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 outline-none"
              placeholder="Enter your password"
              required
            />
          </div>

          <button 
            type="submit" 
            className="w-full bg-gradient-to-r from-blue-600 to-indigo-600 text-white py-2.5 rounded-lg font-semibold hover:from-blue-700 hover:to-indigo-700 transition"
          >
            Login
          </button>

        </form>
      </div>
    </div>
  );
}

export default LoginPage;