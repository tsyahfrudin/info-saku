import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/accounts/domain/entities/account_entity.dart';
import '../../features/accounts/presentation/pages/account_form_page.dart';
import '../../features/accounts/presentation/pages/accounts_page.dart';
import '../../features/categories/domain/entities/category_entity.dart';
import '../../features/categories/presentation/pages/categories_page.dart';
import '../../features/categories/presentation/pages/category_form_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/obligations/domain/entities/obligation_entity.dart';
import '../../features/obligations/presentation/pages/obligation_detail_page.dart';
import '../../features/obligations/presentation/pages/obligation_form_page.dart';
import '../../features/obligations/presentation/pages/obligations_page.dart';
import '../../features/settings/presentation/pages/backup_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/transactions/domain/entities/transaction_entity.dart';
import '../../features/transactions/presentation/pages/transaction_detail_page.dart';
import '../../features/transactions/presentation/pages/transaction_form_page.dart';
import '../../features/transactions/presentation/pages/transactions_page.dart';
import '../../features/transfers/domain/entities/transfer_entity.dart';
import '../../features/transfers/presentation/pages/transfer_detail_page.dart';
import '../../features/transfers/presentation/pages/transfer_form_page.dart';
import '../../features/transfers/presentation/pages/transfers_page.dart';
import '../../shared/widgets/navigation_shell.dart';
import '../../shared/widgets/splash_page.dart';

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoriesPage(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => const CategoryFormPage(),
          ),
          GoRoute(
            path: 'edit/:id',
            builder: (context, state) {
              return CategoryFormPage(
                category: state.extra as CategoryEntity?,
                key: ValueKey('category_edit_${state.pathParameters['id']}'),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/transfers',
        builder: (context, state) => const TransfersPage(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => const TransferFormPage(),
          ),
          GoRoute(
            path: 'edit/:id',
            builder: (context, state) {
              return TransferFormPage(
                transfer: state.extra as TransferEntity?,
                key: ValueKey('transfer_edit_${state.pathParameters['id']}'),
              );
            },
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              return TransferDetailPage(
                transfer: state.extra as TransferEntity,
                key: ValueKey('transfer_detail_${state.pathParameters['id']}'),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/backup',
        builder: (context, state) => const BackupPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return NavigationShellScaffold(shell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) => const TransactionsPage(),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (context, state) {
                      return TransactionFormPage(
                        obligationToSettle: state.extra as ObligationEntity?,
                      );
                    },
                  ),
                  GoRoute(
                    path: 'edit/:id',
                    builder: (context, state) {
                      return TransactionFormPage(
                        transaction: state.extra as TransactionEntity?,
                        key: ValueKey('transaction_edit_${state.pathParameters['id']}'),
                      );
                    },
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      return TransactionDetailPage(
                        transaction: state.extra as TransactionEntity,
                        key: ValueKey('transaction_detail_${state.pathParameters['id']}'),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/obligations',
                builder: (context, state) => const ObligationsPage(),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (context, state) => const ObligationFormPage(),
                  ),
                  GoRoute(
                    path: 'edit/:id',
                    builder: (context, state) {
                      return ObligationFormPage(
                        obligation: state.extra as ObligationEntity?,
                        key: ValueKey('obligation_edit_${state.pathParameters['id']}'),
                      );
                    },
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      return ObligationDetailPage(
                        obligation: state.extra as ObligationEntity,
                        key: ValueKey('obligation_detail_${state.pathParameters['id']}'),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/accounts',
                builder: (context, state) => const AccountsPage(),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (context, state) => const AccountFormPage(),
                  ),
                  GoRoute(
                    path: 'edit/:id',
                    builder: (context, state) {
                      return AccountFormPage(
                        account: state.extra as AccountEntity?,
                        key: ValueKey('account_edit_${state.pathParameters['id']}'),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
