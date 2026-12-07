class Birthday {
  const Birthday({
    this.id,
    required this.name,
    required this.dateOfBirth,
    this.phoneNumber = '',
    this.notes = '',
    this.reminderTime = '09:00',
  });

  final int? id;
  final String name;
  final DateTime dateOfBirth;
  final String phoneNumber;
  final String notes;
  final String reminderTime;

  Map<String, Object?> toMap() => {
    'Birthday_ID': id,
    'Name': name.trim(),
    'Date_of_Birth':
        '${dateOfBirth.year.toString().padLeft(4, '0')}-${dateOfBirth.month.toString().padLeft(2, '0')}-${dateOfBirth.day.toString().padLeft(2, '0')}',
    'Phone_Number': phoneNumber.trim(),
    'Notes': notes.trim(),
    'Reminder_Time': reminderTime,
  };

  factory Birthday.fromMap(Map<String, Object?> map) => Birthday(
    id: map['Birthday_ID'] as int?,
    name: map['Name'] as String,
    dateOfBirth: DateTime.parse(map['Date_of_Birth'] as String),
    phoneNumber: (map['Phone_Number'] as String?) ?? '',
    notes: (map['Notes'] as String?) ?? '',
    reminderTime: (map['Reminder_Time'] as String?) ?? '09:00',
  );

  Birthday copyWith({
    int? id,
    String? name,
    DateTime? dateOfBirth,
    String? phoneNumber,
    String? notes,
    String? reminderTime,
  }) => Birthday(
    id: id ?? this.id,
    name: name ?? this.name,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    notes: notes ?? this.notes,
    reminderTime: reminderTime ?? this.reminderTime,
  );
}
