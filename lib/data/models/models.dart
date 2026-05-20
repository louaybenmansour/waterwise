class AppUser {
  final String id, email, name, provider;
  final String? avatar;
  AppUser({required this.id, required this.email, required this.name, required this.provider, this.avatar});
  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
    id: m['id'], email: m['email'], name: m['name'], provider: m['provider'], avatar: m['avatar'],
  );
}

class Household {
  final String id, userId, name;
  final int occupants;
  Household({required this.id, required this.userId, required this.name, required this.occupants});
  factory Household.fromMap(Map<String, dynamic> m) => Household(
    id: m['id'], userId: m['user_id'], name: m['name'], occupants: m['occupants'] ?? 1,
  );
}

class ConsumptionEntry {
  final String id, householdId;
  final DateTime date;
  final double bathroom, kitchen, laundry, gardening;
  final String? note;
  ConsumptionEntry({
    required this.id, required this.householdId, required this.date,
    required this.bathroom, required this.kitchen, required this.laundry, required this.gardening,
    this.note,
  });
  double get total => bathroom + kitchen + laundry + gardening;
  factory ConsumptionEntry.fromMap(Map<String, dynamic> m) => ConsumptionEntry(
    id: m['id'], householdId: m['household_id'],
    date: DateTime.fromMillisecondsSinceEpoch(m['date']),
    bathroom: (m['bathroom'] as num).toDouble(),
    kitchen: (m['kitchen'] as num).toDouble(),
    laundry: (m['laundry'] as num).toDouble(),
    gardening: (m['gardening'] as num).toDouble(),
    note: m['note'],
  );
  Map<String, dynamic> toMap() => {
    'id': id, 'household_id': householdId, 'date': date.millisecondsSinceEpoch,
    'bathroom': bathroom, 'kitchen': kitchen, 'laundry': laundry, 'gardening': gardening, 'note': note,
  };
}
