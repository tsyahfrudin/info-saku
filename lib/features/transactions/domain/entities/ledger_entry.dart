import '../../../transfers/domain/entities/transfer_entity.dart';
import 'transaction_entity.dart';

enum LedgerEntryType { transaction, transfer }

/// Satu baris pada daftar transaksi gabungan (transaksi + transfer).
class LedgerEntry {
  const LedgerEntry._({
    required this.type,
    this.transaction,
    this.transfer,
  });

  factory LedgerEntry.transaction(TransactionEntity transaction) {
    return LedgerEntry._(
      type: LedgerEntryType.transaction,
      transaction: transaction,
    );
  }

  factory LedgerEntry.transfer(TransferEntity transfer) {
    return LedgerEntry._(
      type: LedgerEntryType.transfer,
      transfer: transfer,
    );
  }

  final LedgerEntryType type;
  final TransactionEntity? transaction;
  final TransferEntity? transfer;

  bool get isTransfer => type == LedgerEntryType.transfer;

  int get id => isTransfer ? transfer!.id : transaction!.id;

  DateTime get date =>
      isTransfer ? transfer!.transferDate : transaction!.transactionDate;

  double get amount => isTransfer ? transfer!.amount : transaction!.amount;
}
