// ==========================================
// FILE: lib/screens/sections/settings_section.dart
// ==========================================
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../models/profile.dart';
import '../../database/database_helper.dart';

class SettingsSection extends StatefulWidget {
  const SettingsSection({Key? key}) : super(key: key);

  @override
  State<SettingsSection> createState() => _SettingsSectionState();
}

class _SettingsSectionState extends State<SettingsSection> {
  Profile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await DatabaseHelper().getProfile();
    if (profile == null) {
      // Initialize default profile if none exists
      await DatabaseHelper().initializeDefaultProfile();
      final newProfile = await DatabaseHelper().getProfile();
      setState(() {
        _profile = newProfile;
        _isLoading = false;
      });
    } else {
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleBiometric(bool enabled) async {
    if (_profile != null) {
      final updatedProfile = Profile(
        id: _profile!.id,
        name: _profile!.name,
        hardwareId: _profile!.hardwareId,
        biometricEnabled: enabled,
      );
      await DatabaseHelper().updateProfile(updatedProfile);
      setState(() {
        _profile = updatedProfile;
      });
    }
  }

  Future<void> _exportData() async {
    try {
      final data = await DatabaseHelper().exportData();
      
      // Convert to CSV
      List<List<dynamic>> csvData = [];
      
      // Profile
      csvData.add(['Profile']);
      csvData.add(['ID', 'Name', 'Hardware ID', 'Biometric Enabled']);
      for (var profile in data['profile']) {
        csvData.add([
          profile['id'],
          profile['name'],
          profile['hardwareId'],
          profile['biometricEnabled'] == 1 ? 'Yes' : 'No'
        ]);
      }
      
      // Wallets
      csvData.add([]);
      csvData.add(['Wallets']);
      csvData.add(['ID', 'Label', 'Balance', 'Type', 'Vault ID', 'Color Start', 'Color End']);
      for (var wallet in data['wallets']) {
        csvData.add([
          wallet['id'],
          wallet['label'],
          wallet['balance'],
          wallet['type'],
          wallet['vaultId'],
          wallet['colorStart'],
          wallet['colorEnd']
        ]);
      }
      
      // Transactions
      csvData.add([]);
      csvData.add(['Transactions']);
      csvData.add(['ID', 'Name', 'Category', 'Value', 'Icon', 'Color', 'Is Positive', 'Date']);
      for (var transaction in data['transactions']) {
        csvData.add([
          transaction['id'],
          transaction['name'],
          transaction['category'],
          transaction['value'],
          transaction['icon'],
          transaction['color'],
          transaction['isPositive'] == 1 ? 'Yes' : 'No',
          transaction['date']
        ]);
      }
      
      String csv = const ListToCsvConverter().convert(csvData);
      
      // Get directory
      Directory? directory;
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }
      
      String fileName = 'aura_finance_export_${DateTime.now().millisecondsSinceEpoch}.csv';
      File file = File('${directory!.path}/$fileName');
      await file.writeAsString(csv);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data exported to ${file.path}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  Future<void> _resetData() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Data'),
        content: const Text('This will permanently delete all data and restore defaults. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await DatabaseHelper().resetDatabase();
              // Reload profile after reset (will initialize default if needed)
              await _loadProfile();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All data deleted successfully')),
              );
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        const SizedBox(height: 24),
        _buildProfile(),
        const SizedBox(height: 32),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('SECURITY & DATA', style: AppTextStyles.captionBold),
          ),
        ),
        const SizedBox(height: 16),
        _buildSettingItem(
          Icons.fingerprint,
          'Biometric Lock',
          _profile?.biometricEnabled == true ? 'Sidik jari aktif' : 'Sidik jari nonaktif',
          toggle: true,
          toggleValue: _profile?.biometricEnabled ?? true,
          onToggle: _toggleBiometric,
        ),
        const SizedBox(height: 16),
        _buildSettingItem(
          Icons.storage,
          'Manage Local DB',
          '124 MB digunakan',
          onTap: () {
            // Could show DB info dialog
          },
        ),
        const SizedBox(height: 16),
        _buildSettingItem(
          Icons.download,
          'Ekspor Data (.csv)',
          'Simpan ke memori HP',
          onTap: _exportData,
        ),
        const SizedBox(height: 16),
        _buildSettingItem(
          Icons.delete_outline,
          'Reset Data',
          'Hapus permanen database',
          isDanger: true,
          onTap: _resetData,
        ),
        const SizedBox(height: 40), // Extra space for stability
      ],
    );
  }

  Widget _buildProfile() {
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.accentBlue, Color(0xFF2563EB)],
            ),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 4),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentBlue.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, color: AppColors.accentBlue, size: 40),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _profile?.name ?? 'User',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text('HARDWARE ID: ${_profile?.hardwareId ?? 'N/A'}', style: AppTextStyles.subtitle.copyWith(letterSpacing: 2)),
      ],
    );
  }

  Widget _buildSettingItem(
    IconData icon,
    String label,
    String subtitle, {
    bool toggle = false,
    bool toggleValue = false,
    Function(bool)? onToggle,
    Function()? onTap,
    bool isDanger = false,
  }) {
    Widget item = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.glass(),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border()),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.glass(),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isDanger ? AppColors.accentRed : Colors.grey[300],
              size: 18,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isDanger ? AppColors.accentRed : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          if (toggle)
            GestureDetector(
              onTap: () => onToggle?.call(!toggleValue),
              child: Container(
                width: 40,
                height: 20,
                decoration: BoxDecoration(
                  color: toggleValue ? AppColors.accentBlue : Colors.grey[600],
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.all(4),
                child: Align(
                  alignment: toggleValue ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            )
          else
            Icon(Icons.chevron_right, color: Colors.grey[700], size: 16),
        ],
      ),
    );

    if (onTap != null && !toggle) {
      item = GestureDetector(onTap: onTap, child: item);
    }

    return item;
  }
}