import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/launcher.dart';
import '../../../../widgets/common.dart';
import '../../../../widgets/form_fields.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final AuthViewModel authViewModel;
  const LoginScreen({super.key, required this.authViewModel});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;
  bool _remember = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _fillSample(String email, String pass) {
    _email.text = email;
    _password.text = pass;
    setState(() {});
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await widget.authViewModel.login(
      _email.text.trim(),
      _password.text.trim(),
    );

    if (success && mounted) {
      showToast(
        context,
        widget.authViewModel.successMessage ?? 'Berhasil masuk.',
      );
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    } else if (mounted && widget.authViewModel.errorMessage != null) {
      showToast(context, widget.authViewModel.errorMessage!);
    }
  }

  void _backToSite() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacementNamed('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.authViewModel,
          builder: (context, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _topActionRow(),
                  const SizedBox(height: 16),
                  _editorialHeader(),
                  const SizedBox(height: 20),
                  _sampleAccountsCard(),
                  const SizedBox(height: 16),
                  _formCard(),
                  const SizedBox(height: 20),
                  _footerLinks(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _topActionRow() {
    return Row(
      children: [
        SquareIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Kembali ke situs',
          size: 44,
          onPressed: _backToSite,
        ),
        const Spacer(),
        const PillChip(
          'Portal Dinoyo',
          background: AppColors.surfaceMuted,
          foreground: AppColors.primaryDark,
        ),
      ],
    );
  }

  Widget _editorialHeader() {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: AppShadows.primaryButton,
          ),
          child: Text(
            'KD',
            style: AppText.serif(
              size: 22,
              weight: FontWeight.w700,
              color: AppColors.background,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Masuk ke Akun Anda',
          textAlign: TextAlign.center,
          style: AppText.h2.copyWith(fontSize: 26),
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            'Akses kurasi AI, favorit sanggar, dan pengelolaan profil pengrajin Kampung Wisata Keramik Dinoyo.',
            textAlign: TextAlign.center,
            style: AppText.body13,
          ),
        ),
      ],
    );
  }

  Widget _sampleAccountsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.touch_app_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Akun Contoh Cepat (Ketuk untuk isi otomatis)',
                  style: AppText.inter(
                    size: 11,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _sampleChip(
                label: 'Admin',
                icon: Icons.verified_user_outlined,
                onTap: () => _fillSample('admin@dinoyo.id', 'admin123'),
              ),
              _sampleChip(
                label: 'Pengrajin (Sari)',
                icon: Icons.storefront_outlined,
                onTap: () => _fillSample('sari@dinoyo.id', 'sari123'),
              ),
              _sampleChip(
                label: 'Wisatawan (Robbi)',
                icon: Icons.person_outline_rounded,
                onTap: () => _fillSample('robbi@student.ac.id', 'robbi123'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sampleChip({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final activeEmail = _email.text.trim();
    final isSelected = (label == 'Admin' && activeEmail == 'admin@dinoyo.id') ||
        (label.startsWith('Pengrajin') && activeEmail == 'sari@dinoyo.id') ||
        (label.startsWith('Wisatawan') &&
            activeEmail == 'robbi@student.ac.id');
    final radius = BorderRadius.circular(12);
    return Material(
      color: isSelected ? AppColors.tan : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppText.inter(
                    size: 12,
                    weight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _formCard() {
    final vm = widget.authViewModel;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (vm.errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.offBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.brick.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: AppColors.offFg,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        vm.errorMessage!,
                        style: AppText.inter(
                          size: 12,
                          weight: FontWeight.w500,
                          color: AppColors.offFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            AppTextField(
              label: 'Email atau Username',
              hint: 'nama@email.com',
              icon: Icons.mail_outline_rounded,
              controller: _email,
              required: true,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Kata Sandi',
              hint: 'Masukkan minimal 6 karakter',
              icon: Icons.lock_outline_rounded,
              controller: _password,
              required: true,
              obscure: !_showPassword,
              suffix: SizedBox(
                width: 48,
                height: 48,
                child: IconButton(
                  tooltip: _showPassword
                      ? 'Sembunyikan kata sandi'
                      : 'Tampilkan kata sandi',
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                InkWell(
                  onTap: () => setState(() => _remember = !_remember),
                  borderRadius: BorderRadius.circular(10),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _remember
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text('Ingat saya', style: AppText.inter(size: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => showToast(
                    context,
                    'Silakan hubungi admin atau daftar akun baru.',
                  ),
                  child: Text(
                    'Lupa kata sandi?',
                    style: AppText.inter(
                      size: 12,
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppButton(
              label: vm.isLoading ? 'Memproses...' : 'Masuk',
              fontSize: 14,
              minHeight: 50,
              onPressed: vm.isLoading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _footerLinks() {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Belum memiliki akun? ', style: AppText.body13),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        RegisterScreen(authViewModel: widget.authViewModel),
                  ),
                );
              },
              child: Text(
                'Daftar Sekarang',
                style: AppText.inter(
                  size: 13,
                  weight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onPressed: _backToSite,
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 16,
              color: AppColors.primary,
            ),
            label: Text(
              'Kembali ke Beranda',
              style: AppText.inter(
                size: 13,
                weight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
