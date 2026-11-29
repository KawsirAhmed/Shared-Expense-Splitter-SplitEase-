
class SplitException implements Exception {
  final String message;
  SplitException(this.message);
  @override
  String toString() => message;
}

class SplitCalculator {
  /// Equal split with fair remainder distribution.
  /// e.g. 100 cents / 3 -> {a:34, b:33, c:33}. Deterministic (sorted uids).
  static Map<String, int> equalSplit(int amount, List<String> memberIds) {
    if (memberIds.isEmpty) throw SplitException('No members selected');
    if (amount <= 0) throw SplitException('Amount must be positive');
    final ids = List<String>.from(memberIds)..sort();
    final n = ids.length;
    final base = amount ~/ n;
    final remainder = amount % n;
    final result = <String, int>{};
    for (var i = 0; i < n; i++) {
      result[ids[i]] = base + (i < remainder ? 1 : 0);
    }
    return result;
  }

  /// Exact split: caller supplies per-uid amounts. Must sum to `amount`.
  static Map<String, int> exactSplit(int amount, Map<String, int> shares) {
    if (amount <= 0) throw SplitException('Amount must be positive');
    final clean = <String, int>{};
    shares.forEach((uid, v) {
      if (v < 0) throw SplitException('Shares cannot be negative');
      if (v > 0) clean[uid] = v;
    });
    if (clean.isEmpty) throw SplitException('Add at least one share');
    final total = clean.values.fold<int>(0, (a, b) => a + b);
    if (total != amount) {
      throw SplitException(
          'Shares (${total / 100}) must equal total (${amount / 100})');
    }
    return clean;
  }

  /// Percentage split. Percents must total 100 (tolerance 0.01).
  /// Rounds down then assigns leftover cents to the largest fractional parts.
  static Map<String, int> percentSplit(int amount, Map<String, double> percents) {
    if (amount <= 0) throw SplitException('Amount must be positive');
    final total = percents.values.fold<double>(0, (a, b) => a + b);
    if ((total - 100).abs() > 0.01) {
      throw SplitException(
          'Percentages must total 100 (got ${total.toStringAsFixed(2)})');
    }
    final ids = percents.keys.toList()..sort();
    final raw = <String, double>{
      for (final id in ids) id: amount * percents[id]! / 100.0,
    };
    final result = <String, int>{};
    int sumFloor = 0;
    for (final id in ids) {
      final f = raw[id]!.floor();
      result[id] = f;
      sumFloor += f;
    }
    int remainder = amount - sumFloor;
    if (remainder > 0) {
      final order = ids
          .map((id) => MapEntry(id, raw[id]! - raw[id]!.floor()))
          .toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      for (var i = 0; i < remainder; i++) {
        final id = order[i % order.length].key;
        result[id] = result[id]! + 1;
      }
    }
    return result;
  }
}
