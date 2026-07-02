// taste-skill v2: Hero fits viewport, single accent, asymmetric layout.
// Login screen — analytics-first, one master consent toggle, premium.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  String _step = 'phone';
  bool _consent = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _requestOtp() {
    if (!_consent) {
      _toast('Setujui program analitik & reward untuk melanjutkan.');
      return;
    }
    final raw = _phoneCtrl.text.trim();
    if (raw.length < 8) {
      _toast('Nomor HP tidak valid (min 8 digit).');
      return;
    }
    final provider = context.read<AppProvider>();
    provider.acceptConsent();
    provider.requestOtp(_phoneCtrl.text);
    setState(() {
      _step = 'otp';
      _otpCtrl.text = '';
    });
  }

  Future<void> _verifyOtp() async {
    final result = await context.read<AppProvider>().verifyOtp(_otpCtrl.text);
    if (!mounted) return;
    if (result['ok'] != true) {
      _toast(result['message'] as String);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final latestOtp = provider.latestOtp;
    final padding = MediaQuery.of(context).padding;

    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.ink,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          surface: AppColors.ink,
          onSurface: Colors.white,
          onSurfaceVariant: AppColors.n400,
        ),
      ),
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 16 + padding.top / 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Brand ──────────────────────────────────────────────────────
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(Icons.cell_tower, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SinyalCare 360',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'Network rewards by Telkomsel',
                          style: TextStyle(color: AppColors.n400, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // ── Hero headline ──────────────────────────────────────────────
                const Text(
                  'Bantu tingkatkan\njaringan Telkomsel.\nDapat kuota gratis.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                    letterSpacing: -1.0,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Scan jaringan otomatis setiap 30 menit, data dikirim '
                  'untuk perbaikan kualitas. Reward kuota langsung masuk!',
                  style: TextStyle(
                    color: AppColors.n400,
                    fontSize: 14.5,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 20),

                // ── Reward highlight chips ────────────────────────────────────
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _FeatureChip(
                      icon: Icons.sync_rounded,
                      label: 'Scan otomatis tiap 30 menit',
                    ),
                    _FeatureChip(
                      icon: Icons.card_giftcard_rounded,
                      label: '25–75 MB per scan',
                    ),
                    _FeatureChip(
                      icon: Icons.shield_rounded,
                      label: 'Maks 8 GB / bulan',
                    ),
                    _FeatureChip(
                      icon: Icons.lock_rounded,
                      label: 'Data dianonimkan',
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Login card ────────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.ink2,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.n700),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Phone field — selalu editable
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Nomor Telkomsel',
                                  style: TextStyle(
                                    color: AppColors.n300,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _PhoneField(controller: _phoneCtrl),
                              ],
                            ),
                          ),
                          if (_step == 'otp')
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  _step = 'phone';
                                  _otpCtrl.clear();
                                }),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.n700,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.edit_rounded,
                                          size: 13, color: AppColors.n400),
                                      SizedBox(width: 4),
                                      Text('Ubah',
                                          style: TextStyle(
                                            color: AppColors.n400,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          )),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),

                      // OTP field
                      if (_step == 'otp') ...[
                        const SizedBox(height: 14),
                        const Text(
                          'Kode OTP',
                          style: TextStyle(
                            color: AppColors.n300,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _OtpField(controller: _otpCtrl),
                        if (latestOtp != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                Icon(Icons.bug_report_rounded,
                                    size: 12, color: AppColors.n500),
                                const SizedBox(width: 6),
                                Text(
                                  'Dev OTP: ',
                                  style: TextStyle(
                                      color: AppColors.n500, fontSize: 12),
                                ),
                                Text(
                                  latestOtp,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],

                      const SizedBox(height: 18),

                      // ── Single master consent toggle ──────────────────────────
                      _ConsentToggle(
                        value: _consent,
                        onChanged: (v) => setState(() => _consent = v),
                      ),

                      const SizedBox(height: 18),

                      // ── Primary CTA ───────────────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _consent
                              ? (_step == 'phone' ? _requestOtp : _verifyOtp)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.n700,
                            disabledForegroundColor: AppColors.n500,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                            textStyle: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.3),
                          ),
                          child: Text(_step == 'phone'
                              ? 'Kirim Kode OTP'
                              : 'Verifikasi & Masuk'),
                        ),
                      ),

                      if (_step == 'otp') ...[
                        const SizedBox(height: 10),
                        Center(
                          child: TextButton(
                            onPressed: () => setState(() {
                              _step = 'phone';
                              _otpCtrl.clear();
                            }),
                            child: Text(
                              'Ganti nomor',
                              style: TextStyle(
                                  color: AppColors.n300, fontSize: 13),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Trust row ─────────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.verified_user_rounded,
                        size: 13, color: AppColors.n500),
                    const SizedBox(width: 5),
                    Text(
                      'BUMN · Data terenkripsi · Consent wajib',
                      style: TextStyle(color: AppColors.n500, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Phone field ─────────────────────────────────────────────────────────────
class _PhoneField extends StatelessWidget {
  final TextEditingController controller;

  const _PhoneField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.phone,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      autofocus: false,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      cursorColor: AppColors.primary,
      cursorWidth: 2,
      decoration: InputDecoration(
        prefixText: '+62 ',
        prefixStyle: const TextStyle(
          color: Colors.white70,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        hintText: '812 3456 7890',
        hintStyle: const TextStyle(
          color: Color(0xFF4A5568),
          fontSize: 17,
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: const Color(0xFF1A2332),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2D3748), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2.5),
        ),
      ),
    );
  }
}

// ─── OTP field ───────────────────────────────────────────────────────────────
class _OtpField extends StatelessWidget {
  final TextEditingController controller;

  const _OtpField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      maxLength: 6,
      autofocus: true,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 28,
        letterSpacing: 12,
        fontWeight: FontWeight.w700,
      ),
      cursorColor: AppColors.primary,
      cursorWidth: 3,
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        counterText: '',
        hintText: '• • • • • •',
        hintStyle: const TextStyle(
          color: Color(0xFF4A5568),
          fontSize: 20,
          letterSpacing: 8,
        ),
        filled: true,
        fillColor: const Color(0xFF1A2332),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2D3748), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2.5),
        ),
      ),
    );
  }
}

// ─── Feature chip ────────────────────────────────────────────────────────────
class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.ink2,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.n700),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.n300,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Master consent toggle ───────────────────────────────────────────────────
class _ConsentToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ConsentToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: value
              ? AppColors.primary.withValues(alpha: 0.08)
              : AppColors.ink,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: value ? AppColors.primary : AppColors.n700,
            width: value ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: value ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: value ? AppColors.primary : AppColors.n500,
                  width: 2,
                ),
              ),
              child: value
                  ? const Icon(Icons.check_rounded,
                      size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saya setuju ikut program analitik & reward',
                    style: TextStyle(
                      color: value ? Colors.white : AppColors.n300,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dengan ini saya menyetujui Terms of Service, Privacy Notice, '
                    'serta pengumpulan data teknis (IP, lokasi perkiraan, sinyal, '
                    'latency, speed test, info perangkat) untuk analitik kualitas '
                    'jaringan Telkomsel. Data dianonimkan dan consent dapat dicabut.',
                    style: TextStyle(
                      color: AppColors.n500,
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}