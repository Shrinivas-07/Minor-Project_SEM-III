import React, { useState, useEffect } from 'react';
import { Link, useNavigate, useLocation } from 'react-router-dom';
import { 
  ArrowRight, Lock, Mail, AlertCircle, 
  KeyRound, CheckCircle2, RotateCcw, ShieldCheck, ArrowLeft, Eye, EyeOff
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import ClearPathLogo from '../components/common/ClearPathLogo';

export default function LoginPage() {
  const navigate = useNavigate();
  const location = useLocation();
  const redirectTo = location.state?.from?.pathname || '/';
  const { signIn, sendOtp, resetPassword } = useAuth();

  const initialMode = new URLSearchParams(location.search).get('mode') === 'forgot' ? 'forgot_email' : 'login';
  const [mode, setMode] = useState(initialMode); // 'login' | 'forgot_email' | 'forgot_otp'
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [otp, setOtp] = useState(['', '', '', '', '', '']);
  const [showPassword, setShowPassword] = useState(false);
  const [resendTimer, setResendTimer] = useState(0);

  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [successMsg, setSuccessMsg] = useState('');
  const [devOtpHint, setDevOtpHint] = useState('');

  useEffect(() => {
    let interval = null;
    if (resendTimer > 0) {
      interval = setInterval(() => setResendTimer((t) => t - 1), 1000);
    }
    return () => clearInterval(interval);
  }, [resendTimer]);

  const handleOtpChange = (val, index) => {
    const clean = val.replace(/[^0-9]/g, '');
    const updated = [...otp];
    updated[index] = clean.slice(-1);
    setOtp(updated);

    if (clean && index < 5) {
      const nextInput = document.getElementById(`login-otp-${index + 1}`);
      if (nextInput) nextInput.focus();
    }
  };

  const handleOtpKeyDown = (e, index) => {
    if (e.key === 'Backspace' && !otp[index] && index > 0) {
      const prevInput = document.getElementById(`login-otp-${index - 1}`);
      if (prevInput) prevInput.focus();
    }
  };

  const handleOtpPaste = (e) => {
    e.preventDefault();
    const pasteData = e.clipboardData.getData('text').trim().replace(/[^0-9]/g, '').slice(0, 6);
    if (pasteData) {
      const updated = [...otp];
      pasteData.split('').forEach((char, i) => {
        if (i < 6) updated[i] = char;
      });
      setOtp(updated);
    }
  };

  const handleSignIn = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      await signIn(email, password);
      navigate(redirectTo, { replace: true });
    } catch (err) {
      setError(err.message || 'Login failed. Please verify your email and password.');
    } finally {
      setLoading(false);
    }
  };

  const handleSendResetOtp = async (e) => {
    e?.preventDefault();
    if (!email) {
      setError('Please provide your registered email address.');
      return;
    }
    setError('');
    setSuccessMsg('');
    setLoading(true);

    try {
      const normalizedEmail = email.trim().toLowerCase();
      const res = await sendOtp(normalizedEmail, '', 'reset');
      setSuccessMsg('A 6-digit verification code has been sent to your email.');
      const previewCode = res?.data?.previewOtp || res?.previewOtp || res?.devOtp;
      if (previewCode) {
        setDevOtpHint(`Developer preview code: ${previewCode}`);
      }
      setMode('forgot_otp');
      setResendTimer(45);
    } catch (err) {
      setError(err.message || 'Failed to dispatch verification code. Please check your email.');
    } finally {
      setLoading(false);
    }
  };

  const handleResetPassword = async (e) => {
    e.preventDefault();
    const fullOtp = otp.join('');
    if (fullOtp.length !== 6) {
      setError('Please enter the complete 6-digit verification code.');
      return;
    }
    if (newPassword.length < 6) {
      setError('Password must contain at least 6 characters.');
      return;
    }
    if (newPassword !== confirmPassword) {
      setError('Passwords do not match. Please re-enter.');
      return;
    }

    setError('');
    setLoading(true);

    try {
      const normalizedEmail = email.trim().toLowerCase();
      await resetPassword(normalizedEmail, fullOtp, newPassword);
      setSuccessMsg('Password updated successfully. Signing you in...');
      setTimeout(async () => {
        try {
          await signIn(normalizedEmail, newPassword);
          navigate(redirectTo, { replace: true });
        } catch {
          setMode('login');
          setPassword(newPassword);
          setSuccessMsg('Password updated. Please sign in with your new password.');
        }
      }, 1000);
    } catch (err) {
      setError(err.message || 'Invalid or expired verification code.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#070918] bg-subtle-grid flex items-center justify-center p-4 py-12 text-slate-100">
      <div className="w-full max-w-md pro-card rounded-2xl p-8 sm:p-10">
        {/* Header */}
        <div className="text-center mb-8">
          <Link to="/" className="inline-block group mb-4">
            <ClearPathLogo variant="dark" size="md" />
          </Link>
          <h1 className="text-2xl font-extrabold text-white tracking-tight">
            {mode === 'login' ? 'Sign in to ClearPath' : mode === 'forgot_email' ? 'Reset your password' : 'Enter verification code'}
          </h1>
          <p className="text-sm text-slate-300 mt-1.5">
            {mode === 'login'
              ? 'Access your saved careers, assessment score, and roadmaps.'
              : mode === 'forgot_email'
              ? 'Enter your email address to receive a 6-digit security code.'
              : `Enter the 6-digit code sent to ${email}`}
          </p>
        </div>

        {/* Auth Mode Switcher */}
        <div className="grid grid-cols-2 gap-1.5 p-1 rounded-xl bg-[#080B1D] border border-white/10 mb-6">
          <span className="py-2 rounded-lg text-xs font-bold text-center text-white bg-brand-600 shadow-sm">
            Sign In
          </span>
          <Link
            to="/register"
            state={location.state}
            className="py-2 rounded-lg text-xs font-semibold text-center text-slate-300 hover:text-white hover:bg-white/5 transition-colors"
          >
            New User? Register
          </Link>
        </div>

        {/* Notifications */}
        {error && (
          <div className="mb-5 p-3.5 rounded-xl bg-rose-500/15 border border-rose-400/35 text-rose-200 text-xs flex items-center gap-2.5">
            <AlertCircle className="w-4 h-4 shrink-0 text-rose-400" />
            <span className="leading-snug">{error}</span>
          </div>
        )}

        {successMsg && (
          <div className="mb-5 p-3.5 rounded-xl bg-emerald-500/15 border border-emerald-400/35 text-emerald-200 text-xs flex items-center gap-2.5">
            <CheckCircle2 className="w-4 h-4 shrink-0 text-emerald-400" />
            <span className="leading-snug">{successMsg}</span>
          </div>
        )}

        {devOtpHint && (
          <div className="mb-5 p-3 rounded-xl bg-amber-500/15 border border-amber-400/35 text-amber-200 text-xs font-mono flex items-center justify-between">
            <span>{devOtpHint}</span>
            <button 
              type="button" 
              onClick={() => {
                const code = devOtpHint.replace(/\D/g, '').slice(0, 6);
                if (code.length === 6) setOtp(code.split(''));
              }}
              className="font-sans font-semibold underline text-amber-200 hover:text-white"
            >
              Auto-fill
            </button>
          </div>
        )}

        {/* Mode 1: Credential Login */}
        {mode === 'login' && (
          <form onSubmit={handleSignIn} className="space-y-5">
            <div>
              <label className="text-xs font-semibold text-slate-200 block mb-1.5">Email address</label>
              <div className="relative">
                <Mail className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="name@university.edu"
                  className="w-full pl-10 pr-4 py-2.5 rounded-xl bg-[#080B1D] border border-white/15 text-sm text-white placeholder-slate-400 focus:outline-none focus:border-sky-400 transition-all"
                  required
                />
              </div>
            </div>

            <div>
              <div className="flex items-center justify-between mb-1.5">
                <label className="text-xs font-semibold text-slate-200">Password</label>
                <button
                  type="button"
                  onClick={() => {
                    setError('');
                    setSuccessMsg('');
                    setMode('forgot_email');
                  }}
                  className="text-xs font-semibold text-sky-400 hover:text-sky-300 transition-colors"
                >
                  Forgot password?
                </button>
              </div>
              <div className="relative">
                <Lock className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type={showPassword ? 'text' : 'password'}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  className="w-full pl-10 pr-10 py-2.5 rounded-xl bg-[#080B1D] border border-white/15 text-sm text-white placeholder-slate-400 focus:outline-none focus:border-sky-400 transition-all"
                  required
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-200"
                  aria-label="Toggle password visibility"
                >
                  {showPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                </button>
              </div>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="w-full py-3 rounded-xl bg-brand-600 hover:bg-brand-500 text-white font-semibold text-sm transition-colors flex items-center justify-center gap-2 disabled:opacity-50 border-b-2 border-brand-800 tactile-btn"
            >
              <span>{loading ? 'Signing in...' : 'Sign In'}</span>
              <ArrowRight className="w-4 h-4" />
            </button>
          </form>
        )}

        {/* Mode 2: Forgot Password - Email Input */}
        {mode === 'forgot_email' && (
          <form onSubmit={handleSendResetOtp} className="space-y-5">
            <div>
              <label className="text-xs font-semibold text-slate-200 block mb-1.5">Registered email</label>
              <div className="relative">
                <Mail className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="name@university.edu"
                  className="w-full pl-10 pr-4 py-2.5 rounded-xl bg-[#080B1D] border border-white/15 text-sm text-white placeholder-slate-400 focus:outline-none focus:border-sky-400 transition-all"
                  required
                />
              </div>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="w-full py-3 rounded-xl bg-brand-600 hover:bg-brand-500 text-white font-semibold text-sm transition-colors flex items-center justify-center gap-2 disabled:opacity-50"
            >
              <span>{loading ? 'Sending code...' : 'Send Verification Code'}</span>
              <KeyRound className="w-4 h-4" />
            </button>

            <button
              type="button"
              onClick={() => {
                setError('');
                setMode('login');
              }}
              className="w-full py-2 text-xs font-medium text-slate-300 hover:text-white flex items-center justify-center gap-1.5 transition-colors"
            >
              <ArrowLeft className="w-3.5 h-3.5" />
              <span>Back to Sign In</span>
            </button>
          </form>
        )}

        {/* Mode 3: Forgot Password - 6-Digit OTP & New Password */}
        {mode === 'forgot_otp' && (
          <form onSubmit={handleResetPassword} className="space-y-5">
            <div>
              <label className="text-xs font-semibold text-slate-200 block mb-2 text-center">
                6-digit verification code
              </label>
              <div className="flex justify-center gap-2" onPaste={handleOtpPaste}>
                {otp.map((digit, idx) => (
                  <input
                    key={idx}
                    id={`login-otp-${idx}`}
                    type="text"
                    maxLength={1}
                    value={digit}
                    onChange={(e) => handleOtpChange(e.target.value, idx)}
                    onKeyDown={(e) => handleOtpKeyDown(e, idx)}
                    className="w-11 h-12 text-center text-lg font-mono font-bold rounded-xl bg-[#080B1D] border border-white/20 text-white focus:outline-none focus:border-sky-400 transition-all"
                  />
                ))}
              </div>
              <div className="flex items-center justify-between mt-3 px-1">
                <span className="text-xs text-slate-400">Didn't receive code?</span>
                <button
                  type="button"
                  disabled={resendTimer > 0 || loading}
                  onClick={handleSendResetOtp}
                  className="text-xs font-semibold text-sky-400 hover:text-sky-300 disabled:text-slate-500 transition-colors flex items-center gap-1"
                >
                  <RotateCcw className="w-3 h-3" />
                  <span>{resendTimer > 0 ? `Resend in ${resendTimer}s` : 'Resend Code'}</span>
                </button>
              </div>
            </div>

            <div>
              <label className="text-xs font-semibold text-slate-200 block mb-1.5">New password</label>
              <div className="relative">
                <Lock className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="password"
                  value={newPassword}
                  onChange={(e) => setNewPassword(e.target.value)}
                  placeholder="Minimum 6 characters"
                  className="w-full pl-10 pr-4 py-2.5 rounded-xl bg-[#080B1D] border border-white/15 text-sm text-white placeholder-slate-400 focus:outline-none focus:border-sky-400 transition-all"
                  required
                />
              </div>
            </div>

            <div>
              <label className="text-xs font-semibold text-slate-200 block mb-1.5">Confirm new password</label>
              <div className="relative">
                <ShieldCheck className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="password"
                  value={confirmPassword}
                  onChange={(e) => setConfirmPassword(e.target.value)}
                  placeholder="Repeat new password"
                  className="w-full pl-10 pr-4 py-2.5 rounded-xl bg-[#080B1D] border border-white/15 text-sm text-white placeholder-slate-400 focus:outline-none focus:border-sky-400 transition-all"
                  required
                />
              </div>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="w-full py-3 rounded-xl bg-brand-600 hover:bg-brand-500 text-white font-semibold text-sm transition-colors flex items-center justify-center gap-2 disabled:opacity-50"
            >
              <span>{loading ? 'Updating Password...' : 'Verify & Reset Password'}</span>
              <CheckCircle2 className="w-4 h-4" />
            </button>

            <button
              type="button"
              onClick={() => {
                setError('');
                setMode('login');
              }}
              className="w-full py-2 text-xs font-medium text-slate-300 hover:text-white flex items-center justify-center gap-1.5 transition-colors"
            >
              <ArrowLeft className="w-3.5 h-3.5" />
              <span>Back to Sign In</span>
            </button>
          </form>
        )}

        {/* Footer Link */}
        <div className="mt-8 pt-6 border-t border-white/10 text-center">
          <p className="text-xs text-slate-300">
            New to ClearPath?{' '}
            <Link to="/register" className="font-semibold text-sky-400 hover:text-sky-300 transition-colors">
              Create a student account
            </Link>
          </p>
        </div>
      </div>
    </div>
  );
}
