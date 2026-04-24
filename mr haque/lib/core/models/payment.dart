class Payment {
  final int? id;
  final int workerId;
  final double amount;
  final String? note;
  final String date;
  final bool smsSent;
  final String? smsTimestamp;
  final String? createdAt;
  // Joined
  final String? workerName;
  final String? workerPhone;

  Payment({
    this.id,
    required this.workerId,
    required this.amount,
    this.note,
    required this.date,
    this.smsSent = false,
    this.smsTimestamp,
    this.createdAt,
    this.workerName,
    this.workerPhone,
  });

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'],
      workerId: map['worker_id'],
      amount: (map['amount'] ?? 0).toDouble(),
      note: map['note'],
      date: map['date'] ?? '',
      smsSent: (map['sms_sent'] ?? 0) == 1,
      smsTimestamp: map['sms_timestamp'],
      createdAt: map['created_at'],
      workerName: map['name'],
      workerPhone: map['phone'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'worker_id': workerId,
      'amount': amount,
      'note': note,
      'date': date,
      'sms_sent': smsSent ? 1 : 0,
      'sms_timestamp': smsTimestamp,
    };
  }
}

class CashbookTransaction {
  final int? id;
  final String type; // 'INCOME' or 'EXPENSE'
  final double amount;
  final String? note;
  final String category;
  final String date;
  final int? timestamp;

  CashbookTransaction({
    this.id,
    required this.type,
    required this.amount,
    this.note,
    this.category = 'Other',
    required this.date,
    this.timestamp,
  });

  factory CashbookTransaction.fromMap(Map<String, dynamic> map) {
    return CashbookTransaction(
      id: map['id'],
      type: map['type'] ?? 'EXPENSE',
      amount: (map['amount'] ?? 0).toDouble(),
      note: map['note'],
      category: map['category'] ?? 'Other',
      date: map['date'] ?? '',
      timestamp: map['timestamp'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'type': type,
      'amount': amount,
      'note': note,
      'category': category,
      'date': date,
      'timestamp': timestamp ?? DateTime.now().millisecondsSinceEpoch,
    };
  }

  bool get isIncome => type == 'INCOME';
}

class Note {
  final int? id;
  final String? title;
  final String content;
  final String date;
  final int? timestamp;

  Note({
    this.id,
    this.title,
    required this.content,
    required this.date,
    this.timestamp,
  });

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'] ?? '',
      date: map['date'] ?? '',
      timestamp: map['timestamp'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'content': content,
      'date': date,
      'timestamp': timestamp ?? DateTime.now().millisecondsSinceEpoch,
    };
  }
}
