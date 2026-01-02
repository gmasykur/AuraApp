// ==========================================
// FILE: lib/database/database_helper.dart
// ==========================================
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/profile.dart';
import '../models/wallet.dart';
import '../models/transaction.dart' as txn;

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'aura_finance.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE profile(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        hardwareId TEXT NOT NULL,
        biometricEnabled INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE wallet(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        label TEXT NOT NULL,
        balance REAL NOT NULL,
        type TEXT NOT NULL,
        vaultId TEXT NOT NULL,
        colorStart INTEGER NOT NULL,
        colorEnd INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        value REAL NOT NULL,
        icon TEXT NOT NULL,
        color INTEGER NOT NULL,
        isPositive INTEGER NOT NULL DEFAULT 0,
        date TEXT NOT NULL
      )
    ''');

    // Insert default data
    await _insertDefaultData(db);
  }

  Future<void> _insertDefaultData(Database db) async {
    // Insert default profile
    await db.insert('profile', {
      'name': 'Andra Pratama',
      'hardwareId': 'XM-992-SEC',
      'biometricEnabled': 1,
    });

    // Insert default wallets
    await db.insert('wallet', {
      'label': 'Main Savings',
      'balance': 88200000.0,
      'type': 'Offline Bank',
      'vaultId': '001',
      'colorStart': 0xFF3B82F6,
      'colorEnd': 0xFF2563EB,
    });

    await db.insert('wallet', {
      'label': 'Daily Cash',
      'balance': 4300000.0,
      'type': 'Physical Vault',
      'vaultId': '002',
      'colorStart': 0xFF10B981,
      'colorEnd': 0xFF047857,
    });

    await db.insert('wallet', {
      'label': 'Emergency Fund',
      'balance': 50000000.0,
      'type': 'Secure Asset',
      'vaultId': '003',
      'colorStart': 0xFF6366F1,
      'colorEnd': 0xFF7C3AED,
    });

    // Insert default transactions
    await db.insert('transactions', {
      'name': 'Apple One Sub',
      'category': 'Hiburan',
      'value': -159000.0,
      'icon': 'shopping_bag',
      'color': 0xFFF97316,
      'isPositive': 0,
      'date': DateTime.now().toIso8601String(),
    });

    await db.insert('transactions', {
      'name': 'Gaji Bulanan',
      'category': 'Pekerjaan',
      'value': 18000000.0,
      'icon': 'show_chart',
      'color': 0xFF10B981,
      'isPositive': 1,
      'date': DateTime.now().toIso8601String(),
    });

    await db.insert('transactions', {
      'name': 'Starbucks Coffee',
      'category': 'Food',
      'value': -55000.0,
      'icon': 'coffee',
      'color': 0xFFCA8A04,
      'isPositive': 0,
      'date': DateTime.now().toIso8601String(),
    });

    await db.insert('transactions', {
      'name': 'Sewa Apartemen',
      'category': 'Properti',
      'value': -4500000.0,
      'icon': 'home',
      'color': 0xFF3B82F6,
      'isPositive': 0,
      'date': DateTime.now().toIso8601String(),
    });
  }

  // Profile operations
  Future<Profile?> getProfile() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('profile', limit: 1);
    if (maps.isNotEmpty) {
      return Profile.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateProfile(Profile profile) async {
    Database db = await database;
    return await db.update(
      'profile',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  // Wallet operations
  Future<List<Wallet>> getWallets() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('wallet');
    return List.generate(maps.length, (i) => Wallet.fromMap(maps[i]));
  }

  Future<int> insertWallet(Wallet wallet) async {
    Database db = await database;
    return await db.insert('wallet', wallet.toMap());
  }

  Future<int> updateWallet(Wallet wallet) async {
    Database db = await database;
    return await db.update(
      'wallet',
      wallet.toMap(),
      where: 'id = ?',
      whereArgs: [wallet.id],
    );
  }

  Future<int> deleteWallet(int id) async {
    Database db = await database;
    return await db.delete('wallet', where: 'id = ?', whereArgs: [id]);
  }

  // Transaction operations
  Future<List<txn.Transaction>> getTransactions() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('transactions', orderBy: 'date DESC');
    return List.generate(maps.length, (i) => txn.Transaction.fromMap(maps[i]));
  }

  Future<int> insertTransaction(txn.Transaction transaction) async {
    Database db = await database;
    return await db.insert('transactions', transaction.toMap());
  }

  Future<int> updateTransaction(txn.Transaction transaction) async {
    Database db = await database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    Database db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // Export data
  Future<Map<String, dynamic>> exportData() async {
    Database db = await database;
    List<Map<String, dynamic>> profiles = await db.query('profile');
    List<Map<String, dynamic>> wallets = await db.query('wallet');
    List<Map<String, dynamic>> transactions = await db.query('transactions');

    return {
      'profile': profiles,
      'wallets': wallets,
      'transactions': transactions,
    };
  }

  // Reset database (complete deletion)
  Future<void> resetDatabase() async {
    Database db = await database;
    await db.delete('profile');
    await db.delete('wallet');
    await db.delete('transactions');
    // Note: No default data insertion - complete deletion
  }

  // Initialize default profile if none exists
  Future<void> initializeDefaultProfile() async {
    final profile = await getProfile();
    if (profile == null) {
      Database db = await database;
      await db.insert('profile', {
        'name': 'User',
        'hardwareId': 'UNKNOWN',
        'biometricEnabled': 1,
      });
    }
  }
}