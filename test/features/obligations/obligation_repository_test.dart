import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';
import 'package:infosaku/features/obligations/data/datasources/obligation_local_data_source.dart';
import 'package:infosaku/features/obligations/data/repositories/obligation_repository_impl.dart';
import 'package:infosaku/features/obligations/domain/entities/obligation_enums.dart';
import 'package:infosaku/features/obligations/domain/repositories/obligation_repository.dart';

void main() {
  late AppDatabase db;
  late ObligationRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final dao = DaoSet(db);
    repository = ObligationRepositoryImpl(ObligationLocalDataSource(dao));
  });

  tearDown(() async {
    await db.close();
  });

  group('ObligationRepository', () {
    test('createObligation menyimpan dan watch menampilkan', () async {
      final id = await repository.createObligation(
        type: ObligationType.bill,
        name: 'Listrik',
        amount: 250000,
        dueDate: DateTime(2026, 10, 1),
        reminderDays: 3,
      );

      final list = await repository.watchObligations().first;
      expect(list, hasLength(1));
      expect(list.first.id, id);
      expect(list.first.type, ObligationType.bill);
      expect(list.first.name, 'Listrik');
      expect(list.first.amount, closeTo(250000, 0.001));
      expect(list.first.reminderDays, 3);
    });

    test('watchObligations memfilter berdasarkan jenis', () async {
      await repository.createObligation(
        type: ObligationType.debt,
        name: 'Pinjam Andi',
        amount: 500000,
      );
      await repository.createObligation(
        type: ObligationType.receivable,
        name: 'Tagih Budi',
        amount: 200000,
      );

      final debts =
          await repository.watchObligations(type: ObligationType.debt).first;
      final receivables =
          await repository.watchObligations(type: ObligationType.receivable).first;

      expect(debts, hasLength(1));
      expect(debts.first.name, 'Pinjam Andi');
      expect(receivables, hasLength(1));
      expect(receivables.first.name, 'Tagih Budi');
    });

    test('updateObligation mengubah data', () async {
      final id = await repository.createObligation(
        type: ObligationType.bill,
        name: 'Internet',
        amount: 300000,
      );

      await repository.updateObligation(
        id: id,
        type: ObligationType.bill,
        name: 'Internet Baru',
        amount: 350000,
        reminderDays: 7,
      );

      final detail = await repository.getObligationById(id);
      expect(detail!.name, 'Internet Baru');
      expect(detail.amount, closeTo(350000, 0.001));
      expect(detail.reminderDays, 7);
    });

    test('markPaid mengubah status menjadi PAID', () async {
      final id = await repository.createObligation(
        type: ObligationType.bill,
        name: 'Listrik',
        amount: 250000,
      );

      await repository.markPaid(id);

      final detail = await repository.getObligationById(id);
      expect(detail!.isPaid, isTrue);
      expect(detail.status, ObligationStatus.paid);
    });

    test('effectiveStatus OVERDUE saat jatuh tempo lewat dan belum dibayar',
        () async {
      final id = await repository.createObligation(
        type: ObligationType.bill,
        name: 'Listrik Lama',
        amount: 100000,
        dueDate: DateTime(2020, 1, 1),
      );

      final detail = await repository.getObligationById(id);
      expect(detail!.effectiveStatus, ObligationStatus.overdue);
    });

    test('deleteObligation menghapus kewajiban', () async {
      final id = await repository.createObligation(
        type: ObligationType.debt,
        name: 'Hutang',
        amount: 10000,
      );

      await repository.deleteObligation(id);

      expect(await repository.watchObligations().first, isEmpty);
    });
  });
}