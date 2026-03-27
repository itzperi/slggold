import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/onboarding/splash_screen.dart' as real_splash;
import '../../presentation/screens/onboarding/customer_type_screen.dart' as real_customer_type;
import '../../presentation/screens/registration/reg_step1_screen.dart';
import '../../presentation/screens/registration/reg_step2_screen.dart';
import '../../presentation/screens/registration/reg_step3_screen.dart';
import '../../presentation/screens/registration/reg_step4_screen.dart';
import '../../presentation/screens/registration/reg_success_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/pin_setup_screen.dart';
import '../../presentation/screens/auth/pin_entry_screen.dart';
import '../../presentation/screens/main/home/home_screen.dart' as real_home;
import '../../presentation/screens/main/portfolio/portfolio_screen.dart' as real_portfolio;
import '../../presentation/screens/main/history/transaction_history_screen.dart' as real_transaction;
import '../../presentation/screens/main/schemes/schemes_screen.dart' as real_schemes;
import '../../presentation/screens/main/profile/profile_screen.dart' as real_profile;
import '../../presentation/screens/admin/admin_login_screen.dart' as real_admin_login;
import '../../presentation/screens/admin/admin_dashboard_screen.dart' as real_admin_dashboard;
import '../../presentation/screens/admin/admin_scheme_list_screen.dart' as real_admin_schemes;
import '../../presentation/screens/admin/admin_create_scheme_screen.dart' as real_admin_create_scheme;
import '../../presentation/screens/admin/admin_customer_list_screen.dart' as real_admin_customers;
import '../../presentation/screens/admin/admin_customer_detail_screen.dart' as real_admin_customer_detail;
import '../../presentation/screens/admin/admin_gst_screen.dart' as real_admin_gst;
import '../../presentation/screens/admin/admin_reports_screen.dart' as real_admin_reports;

import '../../presentation/screens/main/main_layout.dart';
import '../../presentation/screens/admin/admin_main_layout.dart';

// Keys for shell routing
final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _adminShellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'adminShell');

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const real_splash.SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding/customer-type',
      builder: (context, state) => const real_customer_type.CustomerTypeScreen(),
    ),
    GoRoute(
      path: '/customer-type',
      builder: (context, state) => const real_customer_type.CustomerTypeScreen(),
    ),
    GoRoute(
      path: '/register/step-1',
      builder: (context, state) => const RegStep1Screen(),
    ),
    GoRoute(
      path: '/register/step-2',
      builder: (context, state) => const RegStep2Screen(),
    ),
    GoRoute(
      path: '/register/step-3',
      builder: (context, state) => const RegStep3Screen(),
    ),
    GoRoute(
      path: '/register/step-4',
      builder: (context, state) => const RegStep4Screen(),
    ),
    GoRoute(
      path: '/register/success',
      builder: (context, state) => const RegSuccessScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/auth/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/pin-setup',
      builder: (context, state) => const PinSetupScreen(),
    ),
    GoRoute(
      path: '/pin-entry',
      builder: (context, state) => const PinEntryScreen(),
    ),
    
    // Main App Shell (Customer)
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return CustomerMainLayout(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const real_home.HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/portfolio',
              builder: (context, state) => const real_portfolio.PortfolioScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/transactions',
              builder: (context, state) => const real_transaction.TransactionHistoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/schemes',
              builder: (context, state) => const real_schemes.SchemesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const real_profile.ProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // Admin App Shell
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const real_admin_login.AdminLoginScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AdminMainLayout(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/dashboard',
              builder: (context, state) => const real_admin_dashboard.AdminDashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/schemes',
              builder: (context, state) => const real_admin_schemes.AdminSchemeListScreen(),
              routes: [
                GoRoute(
                  path: 'create',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => const real_admin_create_scheme.AdminCreateSchemeScreen(),
                ),
              ]
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/customers',
              builder: (context, state) => const real_admin_customers.AdminCustomerListScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    return real_admin_customer_detail.AdminCustomerDetailScreen(customerId: id);
                  },
                ),
              ]
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/gst',
              builder: (context, state) => const real_admin_gst.AdminGstScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/reports',
              builder: (context, state) => const real_admin_reports.AdminReportsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
