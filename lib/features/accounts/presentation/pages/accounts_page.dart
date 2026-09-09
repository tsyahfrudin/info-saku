import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/status_widgets.dart';
import '../../domain/entities/account_entity.dart';
import '../providers/accounts_stream_provider.dart';
import '../widgets/account_card.dart';

class AccountsPage extends ConsumerWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/accounts/add'),
        tooltip: 'Tambah akun',
        child: const Icon(Icons.add),
      ),
      body: accountsAsync.when(
        data: (accounts) => _AccountList(accounts: accounts),
        loading: () => const SharedLoading(),
        error: (error, _) =>
            SharedErrorView(error: error, onRetry: () => ref.invalidate(accountsStreamProvider)),
      ),
    );
  }
}

class _AccountList extends StatelessWidget {
  const _AccountList({required this.accounts});

  final List<AccountEntity> accounts;

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) {
      return SharedEmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Belum ada akun',
        subtitle: 'Tambahkan akun pertama kamu untuk mulai mencatat',
        action: FilledButton.icon(
          onPressed: () => context.push('/accounts/add'),
          icon: const Icon(Icons.add),
          label: const Text('Tambah Akun'),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: accounts.length,
      itemBuilder: (context, index) {
        final account = accounts[index];
        return AccountCard(
          account: account,
          onTap: () => context.push(
            '/accounts/edit/${account.id}',
            extra: account,
          ),
        );
      },
    );
  }
}