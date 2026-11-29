import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/launcher.dart';
import '../../../../widgets/common.dart';
import '../../../../widgets/form_fields.dart';
import '../../domain/entities/user.dart';
import '../viewmodels/auth_viewmodel.dart';

class RegisterScreen extends StatefulWidget {
  final AuthViewModel authViewModel;
  const RegisterScreen({super.key, required this.authViewModel});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  UserRole _selectedRole = UserRole.visitor;
  bool _showPassword = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_password.text.trim() != _confirmPassword.text.trim()) {
      showToast(context, 'Konfirmasi kata sandi tidak cocok.');
      return;
    }

    final success = await widget.authViewModel.register(
      name: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text.trim(),
      role: _selectedRole,
      phone: _phone.text.trim(),
    );

    if (success && mounted) {
      showToast(context, 'Pendaftaran berhasil! Selamat datang.');
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    } else if (mounted && widget.authViewModel.errorMessage != null) {
      showToast(context, widget.authViewModel.errorMessage!);
    }
  }

  Widget _passwordVisibilityToggle() {
    return SizedBox(
      width: 48,
      height: 48,
      child: IconButton(
        tooltip:
            _showPassword ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
        onPressed: () => setState(() => _showPassword = !_showPassword),
        icon: Icon(
          _showPassword
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          size: 20,
          color: AppColors.muted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.authViewModel,
          builder: (context, child) {
            final vm = widget.authViewModel;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SquareIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Kembali',
                        size: 44,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const Spacer(),
                      const PillChip(
                        'Registrasi Komunitas',
                        background: AppColors.surfaceMuted,
                        foreground: AppColors.primaryDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _editorialHeader(),
                  const SizedBox(height: 20),
                  _formCard(vm),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Sudah punya akun? ', style: AppText.body13),
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(
                          'Masuk di sini',
                          style: AppText.inter(
                            size: 13,
                            weight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _editorialHeader() {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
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
              size: 21,
              weight: FontWeight.w700,
              color: AppColors.background,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Buat Akun Anda',
          textAlign: TextAlign.center,
          style: AppText.h2.copyWith(fontSize: 26),
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            'Bergabung bersama komunitas wisatawan dan pengrajin Kampung Wisata Keramik Dinoyo.',
            textAlign: TextAlign.center,
            style: AppText.body13,
          ),
        ),
      ],
    );
  }

  Widget _formCard(AuthViewModel vm) {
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
            const FieldLabel('Mendaftar sebagai'),
            Row(
              children: [
                Expanded(
                  child: _roleOption(
                    UserRole.visitor,
                    Icons.person_outline_rounded,
                    'Wisatawan',
                    'Eksplorasi & kurasi',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _roleOption(
                    UserRole.artisan,
                    Icons.storefront_outlined,
                    'Pengrajin',
                    'Kelola sanggar toko',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Nama Lengkap',
              hint: 'Masukkan nama lengkap',
              icon: Icons.person_outline_rounded,
              controller: _name,
              required: true,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Alamat Email',
              hint: 'nama@email.com',
              icon: Icons.mail_outline_rounded,
              controller: _email,
              required: true,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Nomor WhatsApp / HP',
              hint: '08xxxxxxxxxx',
              icon: Icons.phone_outlined,
              controller: _phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Kata Sandi',
              hint: 'Minimal 6 karakter',
              icon: Icons.lock_outline_rounded,
              controller: _password,
              required: true,
              obscure: !_showPassword,
              suffix: _passwordVisibilityToggle(),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Konfirmasi Kata Sandi',
              hint: 'Ulangi kata sandi Anda',
              icon: Icons.lock_reset_outlined,
              controller: _confirmPassword,
              required: true,
              obscure: !_showPassword,
              suffix: _passwordVisibilityToggle(),
            ),
            const SizedBox(height: 22),
            AppButton(
              label: vm.isLoading ? 'Mendaftarkan...' : 'Daftar Sekarang',
              fontSize: 14,
              minHeight: 50,
              onPressed: vm.isLoading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleOption(
    UserRole role,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final selected = _selectedRole == role;
    final radius = BorderRadius.circular(16);
    return Material(
      color: selected ? AppColors.tan : AppColors.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => setState(() => _selectedRole = role),
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      size: 17,
                      color: selected ? AppColors.primaryDark : AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.inter(
                          size: 12,
                          weight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (selected)
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.inter(
                    size: 11,
                    color: AppColors.muted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
