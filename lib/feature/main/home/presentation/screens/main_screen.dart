part of '../../home_imports.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  static final List<Widget> _screens = [
    const HomeTab(),
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<SalesBloc>()),
        BlocProvider(create: (_) => getIt<BranchBloc>()),
        BlocProvider(create: (_) => getIt<InvoiceSetupBloc>()),
        BlocProvider(create: (_) => getIt<SalesCategoryBloc>()),
        BlocProvider.value(value: getIt<BasketBloc>()),
      ],
      child: const SalesTab(),
    ),
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<EntriesBloc>()),
        BlocProvider(create: (_) => getIt<MainAccountsBloc>()),
        BlocProvider(create: (_) => getIt<FillAccountsBloc>()),
        BlocProvider(create: (_) => getIt<VoucherCreationBloc>()),
        BlocProvider(create: (_) => getIt<JournalEntryBloc>()),
        BlocProvider(create: (_) => getIt<CurrenciesBloc>()),
        BlocProvider(create: (_) => getIt<BranchesBloc>()),
      ],
      child: VoucherCreationScreen(),
    ),
    const EmployeeAffairsScreen(),
    BlocProvider(
      create: (_) => getIt<SettingsBloc>(),
      child: const SettingsTab(),
    ),
  ];

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final Set<int> _visitedTabs = {};

  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const InitHome());
    context.read<DailyOperationsBloc>().add(const LoadDailyOperations());
    final topSellingBloc = context.read<TopSellingBloc>();
    if (topSellingBloc.state.status != Status.success) {
      topSellingBloc.add(const LoadTopSellingItems());
    }
    final lowStockBloc = context.read<LowStockBloc>();
    if (lowStockBloc.state.status != Status.success) {
      lowStockBloc.add(const LoadLowStockItems());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavBloc, NavState>(
      builder: (context, state) {
        _visitedTabs.add(state.currentIndex);
        return Scaffold(
          body: IndexedStack(
            index: state.currentIndex,
            children: [
              for (var i = 0; i < MainScreen._screens.length; i++)
                _visitedTabs.contains(i)
                    ? MainScreen._screens[i]
                    : const SizedBox.shrink(),
            ],
          ),
          bottomNavigationBar: _BottomNavBar(currentIndex: state.currentIndex),
          // AI assistant: Home tab only (on POS it would cover the cart and
          // checkout), and only when it can actually work for this user.
          floatingActionButton: state.currentIndex == 0
              ? AssistantEntryButton(
                  available: AssistantAvailability.isAvailable(
                    firebaseReady: FirebaseBootstrap.isFirebaseReady,
                    isAuthenticated: getIt<PermissionService>().isAuthenticated,
                  ),
                  factory: () => getIt<AssistantSessionFactory>(),
                  media: () => getIt<AssistantMediaSource>(),
                )
              : null,
        );
      },
    );
  }
}

class _NavItemData {
  const _NavItemData(this.icon, this.activeIcon, this.labelKey);

  final IconData icon;
  final IconData activeIcon;
  final String labelKey;
}

class _BottomNavBar extends StatelessWidget {
  final int currentIndex;

  const _BottomNavBar({required this.currentIndex});

  static const List<_NavItemData> _items = [
    _NavItemData(Icons.home_outlined, Icons.home_rounded, 'nav_home'),
    _NavItemData(Icons.sell_outlined, Icons.sell_rounded, 'home.pos'),
    _NavItemData(
        Icons.receipt_long_outlined, Icons.receipt_long, 'nav_entries'),
    _NavItemData(
        Icons.badge_outlined, Icons.badge_rounded, 'employee_affairs.title'),
    _NavItemData(
        Icons.settings_outlined, Icons.settings_rounded, 'nav_settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundColor2,
        border: Border(
          top: BorderSide(
            color: AppColors.mainAppColor.withValues(alpha: .12),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .04),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < _items.length; i++)
                _BottomNavItem(
                  index: i,
                  data: _items[i],
                  selected: currentIndex == i,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.index,
    required this.data,
    required this.selected,
  });

  final int index;
  final _NavItemData data;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? AppColors.mainAppColor : AppColors.secondaryAppColor;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: () => context.read<NavBloc>().add(ChangeNavTab(index)),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? data.activeIcon : data.icon,
                  color: color, size: 22.sp),
              SizedBox(height: 4.h),
              Text(
                data.labelKey.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: color,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
