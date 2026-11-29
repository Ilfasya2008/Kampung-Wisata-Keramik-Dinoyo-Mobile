import 'package:flutter/material.dart';

import '../core/services/notification_service.dart';
import '../features/ai_insight/presentation/viewmodels/ai_insight_viewmodel.dart';
import '../features/ai_insight/presentation/views/ai_insight_screen.dart';
import '../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../features/history/presentation/viewmodels/history_viewmodel.dart';
import '../features/history/presentation/views/history_screen.dart';
import '../features/shops/presentation/viewmodels/shop_viewmodel.dart';
import '../features/shops/presentation/views/directory_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import 'contact_screen.dart';
import 'home_screen.dart';

class AppTab {
  static const beranda = 0;
  static const sejarah = 1;
  static const direktori = 2;
  static const aiKurator = 3;
  static const kontak = 4;
}

class MainShell extends StatefulWidget {
  final int initialIndex;
  final AuthViewModel authViewModel;
  final ShopViewModel shopViewModel;
  final HistoryViewModel historyViewModel;
  final AiInsightViewModel aiViewModel;
  final NotificationService notificationService;

  const MainShell({
    super.key,
    this.initialIndex = AppTab.beranda,
    required this.authViewModel,
    required this.shopViewModel,
    required this.historyViewModel,
    required this.aiViewModel,
    required this.notificationService,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;

  static const _items = [
    NavItem('Beranda', Icons.home_outlined, activeIcon: Icons.home_rounded),
    NavItem(
      'Sejarah',
      Icons.history_edu_outlined,
      activeIcon: Icons.history_edu_rounded,
    ),
    NavItem(
      'Direktori',
      Icons.storefront_outlined,
      activeIcon: Icons.storefront_rounded,
    ),
    NavItem(
      'AI Kurator',
      Icons.auto_awesome_outlined,
      activeIcon: Icons.auto_awesome_rounded,
    ),
    NavItem(
      'Kontak',
      Icons.location_on_outlined,
      activeIcon: Icons.location_on_rounded,
    ),
  ];
  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onNavigate: _go,
            authViewModel: widget.authViewModel,
            shopViewModel: widget.shopViewModel,
            historyViewModel: widget.historyViewModel,
            aiViewModel: widget.aiViewModel,
            notificationService: widget.notificationService,
          ),
          HistoryScreen(
            viewModel: widget.historyViewModel,
            onOpenDirectory: () => _go(AppTab.direktori),
          ),
          DirectoryScreen(viewModel: widget.shopViewModel),
          AiInsightScreen(
            viewModel: widget.aiViewModel,
            shopViewModel: widget.shopViewModel,
          ),
          ContactScreen(
            onNavigate: _go,
            notificationService: widget.notificationService,
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        items: _items,
        currentIndex: _index,
        onTap: _go,
      ),
    );
  }
}
