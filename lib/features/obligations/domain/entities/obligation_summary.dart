class ObligationSummary {
  const ObligationSummary({
    required this.period,
    required this.total,
    required this.paid,
    required this.unpaid,
  });

  /// Awal bulan periode berjalan.
  final DateTime period;
  final double total;
  final double paid;
  final double unpaid;
}
