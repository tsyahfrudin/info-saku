import 'dart:async';

import '../../../../core/database/dao_set.dart';
import '../../../../core/database/daos/transactions_dao.dart';

class DashboardLocalDataSource {
  DashboardLocalDataSource(this._daos);

  final DaoSet _daos;

  /// Emits total saldo, diperbarui saat data transaksi/transfer/akun berubah.
  Stream<double> watchTotalBalance() {
    return _watchAggregate(
      sources: [
        _daos.db.select(_daos.db.transactions).watch(),
        _daos.db.select(_daos.db.transfers).watch(),
        _daos.db.select(_daos.db.accounts).watch(),
      ],
      compute: () => _daos.transactions.getTotalBalance(),
    );
  }

  /// Emits ringkasan bulan berjalan, diperbarui saat data transaksi berubah.
  Stream<MonthlySummary> watchMonthlySummary(DateTime month) {
    return _watchAggregate(
      sources: [
        _daos.db.select(_daos.db.transactions).watch(),
      ],
      compute: () => _daos.transactions.getMonthlySummary(month),
    );
  }

  /// Menggabungkan beberapa stream "sinyal perubahan" lalu menghitung ulang
  /// nilai agregat (menggantikan StreamGroup yang tak tersedia).
  static Stream<T> _watchAggregate<T>({
    required List<Stream<Object?>> sources,
    required Future<T> Function() compute,
  }) {
    late final StreamController<T> controller;
    late final List<StreamSubscription<Object?>> subscriptions;

    Future<void> emit() async {
      try {
        if (!controller.isClosed) {
          controller.add(await compute());
        }
      } catch (error, stackTrace) {
        if (!controller.isClosed) {
          controller.addError(error, stackTrace);
        }
      }
    }

    controller = StreamController<T>(
      onListen: () {
        subscriptions = sources
            .map(
              (source) => source.listen(
                (_) => emit(),
                onError: (Object error, StackTrace stackTrace) {
                  if (!controller.isClosed) {
                    controller.addError(error, stackTrace);
                  }
                },
              ),
            )
            .toList();
        emit();
      },
      onCancel: () {
        for (final subscription in subscriptions) {
          subscription.cancel();
        }
      },
    );

    return controller.stream;
  }
}