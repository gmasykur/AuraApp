// ==========================================
// FILE: lib/models/wallet.dart
// ==========================================
class Wallet {
  final int? id;
  final String label;
  final double balance;
  final String type;
  final String vaultId;
  final int colorStart;
  final int colorEnd;

  Wallet({
    this.id,
    required this.label,
    required this.balance,
    required this.type,
    required this.vaultId,
    required this.colorStart,
    required this.colorEnd,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'balance': balance,
      'type': type,
      'vaultId': vaultId,
      'colorStart': colorStart,
      'colorEnd': colorEnd,
    };
  }

  factory Wallet.fromMap(Map<String, dynamic> map) {
    return Wallet(
      id: map['id'],
      label: map['label'],
      balance: map['balance'],
      type: map['type'],
      vaultId: map['vaultId'],
      colorStart: map['colorStart'],
      colorEnd: map['colorEnd'],
    );
  }
}