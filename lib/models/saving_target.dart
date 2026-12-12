class SavingTarget {
  final int? id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final String deadline;
  final String category;
  final String createdAt;

  SavingTarget({
    this.id,
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0.0,
    required this.deadline,
    required this.category,
    required this.createdAt,
  });

  double get progress {
    if (targetAmount <= 0) return 0.0;
    return (currentAmount / targetAmount).clamp(0.0, 1.0);
  }

  double get remainingAmount {
    final remaining = targetAmount - currentAmount;
    return remaining > 0 ? remaining : 0.0;
  }

  bool get isCompleted => currentAmount >= targetAmount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'deadline': deadline,
      'category': category,
      'created_at': createdAt,
    };
  }

  factory SavingTarget.fromMap(Map<String, dynamic> map) {
    return SavingTarget(
      id: map['id'] as int?,
      title: map['title'] as String,
      targetAmount: (map['target_amount'] as num).toDouble(),
      currentAmount: (map['current_amount'] as num).toDouble(),
      deadline: map['deadline'] as String,
      category: map['category'] as String,
      createdAt: map['created_at'] as String,
    );
  }

  SavingTarget copyWith({
    int? id,
    String? title,
    double? targetAmount,
    double? currentAmount,
    String? deadline,
    String? category,
    String? createdAt,
  }) {
    return SavingTarget(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      deadline: deadline ?? this.deadline,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}