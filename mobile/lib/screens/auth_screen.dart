import 'dart:async';
import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/clearpath_logo.dart';

enum _AuthMode { login, register, reset }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  _AuthMode _mode = _AuthMode.login;
  bool _otpSent = false;
  bool _busy = false;
  bool _obscurePass = true;
  int _resendSeconds = 0;
  Timer? _resendTimer;
  String? _errorMsg;
  String? _infoMsg;
  String? _sandboxOtpCode;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _collegeCtrl = TextEditingController();

  String _stream = 'B.Tech / B.E. (Computer Science & AI)';
  String _targetYear = '2027';

  static const _years = ['2024', '2025', '2026', '2027', '2028', '2029', '2030'];

  @override
  void dispose() {
    _resendTimer?.cancel();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _otpCtrl.dispose();
    _collegeCtrl.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 45);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _resendSeconds <= 1) {
        timer.cancel();
        if (mounted) setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _switchMode(_AuthMode m) {
    _resendTimer?.cancel();
    setState(() {
      _mode = m;
      _otpSent = false;
      _resendSeconds = 0;
      _errorMsg = null;
      _infoMsg = null;
      _sandboxOtpCode = null;
      _otpCtrl.clear();
      _confirmCtrl.clear();
    });
  }

  Future<void> _submitLogin(AppState state) async {
    setState(() {
      _busy = true;
      _errorMsg = null;
      _infoMsg = null;
    });
    try {
      await state.login(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _errorMsg = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _requestOtp(AppState state, String purpose) async {
    final email = _emailCtrl.text.trim().toLowerCase();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorMsg = 'Please enter a valid email address.');
      return;
    }
    if (_mode == _AuthMode.register) {
      if (_nameCtrl.text.trim().isEmpty) {
        setState(() => _errorMsg = 'Please enter your full name.');
        return;
      }
      if (_passwordCtrl.text.length < 6) {
        setState(() => _errorMsg = 'Password must be at least 6 characters.');
        return;
      }
    }

    setState(() {
      _busy = true;
      _errorMsg = null;
      _infoMsg = null;
      _sandboxOtpCode = null;
    });
    try {
      final res = await state.sendOtp(
        email: email,
        fullName: _mode == _AuthMode.register ? _nameCtrl.text.trim() : '',
        purpose: purpose,
      );
      _startResendCooldown();
      setState(() {
        _otpSent = true;
        _sandboxOtpCode = res.previewOtp;
        _infoMsg =
            '6-digit verification OTP sent to ${res.email} (valid ${res.expiresInMinutes} mins).';
      });
    } catch (e) {
      setState(() => _errorMsg = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _completeRegistration(AppState state) async {
    final otp = _otpCtrl.text.trim();
    if (otp.length != 6) {
      setState(() => _errorMsg = 'Enter the complete 6-digit OTP code.');
      return;
    }
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    try {
      final email = _emailCtrl.text.trim().toLowerCase();
      await state.register(
        email: email,
        password: _passwordCtrl.text,
        fullName: _nameCtrl.text.trim(),
        otp: otp,
        stream: _stream,
        educationLevel: _stream.contains('Class') ? 'Secondary' : 'Undergraduate',
        college: _collegeCtrl.text.trim(),
        targetYear: _targetYear,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _errorMsg = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _completeReset(AppState state) async {
    final otp = _otpCtrl.text.trim();
    if (otp.length != 6) {
      setState(() => _errorMsg = 'Enter the complete 6-digit OTP code.');
      return;
    }
    if (_passwordCtrl.text.length < 6) {
      setState(() => _errorMsg = 'New password must be at least 6 characters.');
      return;
    }
    if (_passwordCtrl.text != _confirmCtrl.text) {
      setState(() => _errorMsg = 'Passwords do not match.');
      return;
    }

    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    try {
      await state.resetPassword(
        email: _emailCtrl.text.trim().toLowerCase(),
        otp: otp,
        newPassword: _passwordCtrl.text,
      );
      setState(() {
        _mode = _AuthMode.login;
        _otpSent = false;
        _sandboxOtpCode = null;
        _infoMsg = 'Password updated! Sign in with your new password.';
      });
    } catch (e) {
      setState(() => _errorMsg = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final allDegrees = state.degreeCategories.expand((c) => c.degrees).toList();
    final streamValue = allDegrees.contains(_stream)
        ? _stream
        : (allDegrees.isNotEmpty ? allDegrees.first : _stream);

    return Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      appBar: AppBar(title: const Text('ClearPath Account')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        physics: const BouncingScrollPhysics(),
        children: [
          const Center(
            child: ClearPathLogo(
              badgeSize: 44,
              fontSize: 22,
              subtitle: 'Cloud Scholar Sync',
            ),
          ),
          const SizedBox(height: 18),
          SegmentedButton<_AuthMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: _AuthMode.login, label: Text('Sign In')),
              ButtonSegment(
                value: _AuthMode.register,
                label: Text('Create'),
              ),
              ButtonSegment(value: _AuthMode.reset, label: Text('Reset')),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => _switchMode(s.first),
          ),
          const SizedBox(height: 18),
          if (_errorMsg != null)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.roseSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.rose.withValues(alpha: 0.3)),
              ),
              child: Text(
                _errorMsg!,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.rose,
                ),
              ),
            ),
          if (_infoMsg != null)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.emeraldSoft,
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppTheme.emerald.withValues(alpha: 0.3)),
              ),
              child: Text(
                _infoMsg!,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.emerald,
                ),
              ),
            ),
          if (_sandboxOtpCode != null && _otpSent)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.amberSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.amber.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Preview Code: $_sandboxOtpCode',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.amber,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _otpCtrl.text = _sandboxOtpCode!),
                    child: const Text('Auto-fill'),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_mode == _AuthMode.register && !_otpSent) ...[
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Address'),
                ),
                const SizedBox(height: 12),
                if (_mode == _AuthMode.login ||
                    (_mode == _AuthMode.register && !_otpSent) ||
                    (_mode == _AuthMode.reset && _otpSent)) ...[
                  TextField(
                    controller: _passwordCtrl,
                    obscureText: _obscurePass,
                    decoration: InputDecoration(
                      labelText: _mode == _AuthMode.reset
                          ? 'New Password (min 6 chars)'
                          : 'Password',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePass
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 19,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePass = !_obscurePass),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_mode == _AuthMode.reset && _otpSent) ...[
                  TextField(
                    controller: _confirmCtrl,
                    obscureText: _obscurePass,
                    decoration: const InputDecoration(
                      labelText: 'Confirm New Password',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_mode == _AuthMode.register && !_otpSent) ...[
                  if (allDegrees.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: streamValue,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Current Degree or Stream',
                      ),
                      items: allDegrees
                          .map(
                            (d) => DropdownMenuItem(
                              value: d,
                              child: Text(d, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _stream = v);
                      },
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _collegeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'College / School (Optional)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 120,
                        child: DropdownButtonFormField<String>(
                          initialValue: _targetYear,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Year'),
                          items: _years
                              .map(
                                (y) => DropdownMenuItem(value: y, child: Text(y)),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _targetYear = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                if (_otpSent) ...[
                  TextField(
                    controller: _otpCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      labelText: 'Enter 6-Digit Email OTP',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Didn't receive code?",
                        style: TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                      ),
                      TextButton(
                        onPressed: (_resendSeconds > 0 || _busy)
                            ? null
                            : () => _requestOtp(
                                  state,
                                  _mode == _AuthMode.reset
                                      ? 'reset'
                                      : 'registration',
                                ),
                        child: Text(
                          _resendSeconds > 0
                              ? 'Resend in ${_resendSeconds}s'
                              : 'Resend Code',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () {
                          if (_mode == _AuthMode.login) {
                            _submitLogin(state);
                          } else if (_mode == _AuthMode.register) {
                            if (!_otpSent) {
                              _requestOtp(state, 'registration');
                            } else {
                              _completeRegistration(state);
                            }
                          } else {
                            if (!_otpSent) {
                              _requestOtp(state, 'reset');
                            } else {
                              _completeReset(state);
                            }
                          }
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.inkPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          switch (_mode) {
                            _AuthMode.login => 'Sign In to Workspace',
                            _AuthMode.register => _otpSent
                                ? 'Verify OTP & Create Account'
                                : 'Send 6-Digit Email OTP',
                            _AuthMode.reset => _otpSent
                                ? 'Verify OTP & Reset Password'
                                : 'Send Password Reset OTP',
                          },
                        ),
                ),
                if (_mode == _AuthMode.register && _otpSent)
                  TextButton(
                    onPressed: () => setState(() => _otpSent = false),
                    child: const Text('← Edit account details'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
