import 'package:flutter/material.dart';
import 'core/di/injection_container.dart';
import 'features/auth/presentation/views/login_screen.dart';
import 'features/auth/presentation/views/register_screen.dart';
import 'features/auth/domain/entities/user.dart';
import 'features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'features/shops/presentation/viewmodels/shop_viewmodel.dart';
import 'features/shops/presentation/views/admin_dashboard_screen.dart';
import 'screens/main_shell.dart';
import 'screens/persona_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await InjectionContainer.init();
  runApp(const DinoyoApp());
}

class DinoyoApp extends StatelessWidget {
  const DinoyoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kampung Wisata Keramik Dinoyo',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: '/',
      routes: {
        '/': (_) => MainShell(
              authViewModel: InjectionContainer.authViewModel,
              shopViewModel: InjectionContainer.shopViewModel,
              historyViewModel: InjectionContainer.historyViewModel,
              aiViewModel: InjectionContainer.aiViewModel,
              notificationService: InjectionContainer.notificationService,
            ),
        '/login': (_) => LoginScreen(
              authViewModel: InjectionContainer.authViewModel,
            ),
        '/register': (_) => RegisterScreen(
              authViewModel: InjectionContainer.authViewModel,
            ),
        '/admin': (_) => _AdminRouteGate(
              authViewModel: InjectionContainer.authViewModel,
              shopViewModel: InjectionContainer.shopViewModel,
            ),
        '/persona': (_) => const PersonaScreen(),
      },
    );
  }
}

class _AdminRouteGate extends StatefulWidget {
  const _AdminRouteGate({required this.authViewModel, required this.shopViewModel});

  final AuthViewModel authViewModel;
  final ShopViewModel shopViewModel;

  @override
  State<_AdminRouteGate> createState() => _AdminRouteGateState();
}

class _AdminRouteGateState extends State<_AdminRouteGate> {
  late final Future<void> _sessionInitialization;

  @override
  void initState() {
    super.initState();
    _sessionInitialization = widget.authViewModel.initSession();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
        future: _sessionInitialization,
        builder: (context, snapshot) {
          final user = widget.authViewModel.currentUser;
          if (snapshot.connectionState == ConnectionState.done &&
              snapshot.error == null &&
              widget.authViewModel.errorMessage == null &&
              user?.role == UserRole.admin) {
            return AdminDashboardScreen(
              shopViewModel: widget.shopViewModel,
              authViewModel: widget.authViewModel,
            );
          }
          if (snapshot.connectionState == ConnectionState.done) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) Navigator.of(context).pushReplacementNamed('/login');
            });
          }
          return const Scaffold(body: SizedBox.shrink());
        },
      );
}
