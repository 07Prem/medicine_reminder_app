import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../models/medicine_intake.dart';
import '../../providers/medicine_provider.dart';
import '../../widgets/custom_card.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/responsive_container.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'All';
  String? _selectedMedicineId;
  DateTimeRange? _selectedDateRange;

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            appBarTheme: Theme.of(context).appBarTheme.copyWith(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<MedicineProvider>(context);

    if (provider.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Intake History',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final validMedicineFilter = _selectedMedicineId != null &&
            provider.medicines.any((m) => m.id == _selectedMedicineId)
        ? _selectedMedicineId
        : null;

    // Filter local history logs
    final filteredHistory = provider.historyIntakes.where((item) {
      // 1. Status Filter
      if (_filter != 'All' && item.status.toLowerCase() != _filter.toLowerCase()) {
        return false;
      }
      // 2. Medicine Filter
      if (validMedicineFilter != null && item.medicineId != validMedicineFilter) {
        return false;
      }
      // 3. Date Range Filter
      if (_selectedDateRange != null) {
        try {
          final itemDate = DateFormat('yyyy-MM-dd').parse(item.date);
          final start = DateTime(
            _selectedDateRange!.start.year,
            _selectedDateRange!.start.month,
            _selectedDateRange!.start.day,
          );
          final end = DateTime(
            _selectedDateRange!.end.year,
            _selectedDateRange!.end.month,
            _selectedDateRange!.end.day,
            23,
            59,
            59,
          );
          if (itemDate.isBefore(start) || itemDate.isAfter(end)) {
            return false;
          }
        } catch (_) {
          return false;
        }
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Intake History',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
          child: Column(
            children: [
              // Dropdown and Date Range Filters Row
              Row(
                children: [
                  // Medicine Filter Dropdown
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      key: ValueKey(validMedicineFilter),
                      initialValue: validMedicineFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        prefixIcon: Icon(Icons.medication_outlined, size: 20),
                        labelText: 'Filter by Medicine',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Medicines', overflow: TextOverflow.ellipsis),
                        ),
                        ...provider.medicines.map((med) {
                          return DropdownMenuItem<String?>(
                            value: med.id,
                            child: Text(med.name, overflow: TextOverflow.ellipsis),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _selectedMedicineId = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  // Date range picker toggle
                  IconButton(
                    icon: Icon(
                      Icons.date_range_outlined,
                      color: _selectedDateRange != null ? theme.colorScheme.primary : null,
                    ),
                    tooltip: 'Filter by Date Range',
                    onPressed: () => _selectDateRange(context),
                  ),
                  if (_selectedDateRange != null)
                    IconButton(
                      icon: Icon(Icons.clear, color: theme.colorScheme.error),
                      tooltip: 'Clear Date Filter',
                      onPressed: () {
                        setState(() {
                          _selectedDateRange = null;
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingM),

              // Date Range Indicator Chip
              if (_selectedDateRange != null) ...[
                Chip(
                  label: Text(
                    'Dates: ${DateFormat('dd MMM').format(_selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(_selectedDateRange!.end)}',
                  ),
                  onDeleted: () {
                    setState(() {
                      _selectedDateRange = null;
                    });
                  },
                  backgroundColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                  side: BorderSide.none,
                ),
                const SizedBox(height: AppConstants.paddingS),
              ],

              // Filters for status
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All'),
                    const SizedBox(width: AppConstants.paddingS),
                    _buildFilterChip('Taken'),
                    const SizedBox(width: AppConstants.paddingS),
                    _buildFilterChip('Skipped'),
                    const SizedBox(width: AppConstants.paddingS),
                    _buildFilterChip('Missed'),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.paddingM),

              // History list (Dynamic)
              Expanded(
                child: _buildHistoryList(theme, filteredHistory),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _filter == label;
    final theme = Theme.of(context);

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _filter = label;
          });
        }
      },
      selectedColor: theme.colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
        width: 1,
      ),
    );
  }

  Widget _buildHistoryList(ThemeData theme, List<MedicineIntake> list) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_toggle_off,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              'No intake logs found',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (_selectedDateRange != null || _selectedMedicineId != null || _filter != 'All') ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: () {
                  setState(() {
                    _filter = 'All';
                    _selectedMedicineId = null;
                    _selectedDateRange = null;
                  });
                },
                child: const Text('Reset All Filters'),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];

        Color statusColor;
        IconData statusIcon;

        switch (item.status) {
          case 'taken':
            statusColor = AppTheme.getSuccessColor(context);
            statusIcon = Icons.check_circle_outline;
            break;
          case 'skipped':
            statusColor = AppTheme.getWarningColor(context);
            statusIcon = Icons.remove_circle_outline;
            break;
          default:
            statusColor = theme.colorScheme.error;
            statusIcon = Icons.cancel_outlined;
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
          child: CustomCard(
            child: Row(
              children: [
                Icon(
                  statusIcon,
                  color: statusColor,
                  size: 28,
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.medicineName,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.dosage} • ${item.scheduledTime}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatDateString(item.date),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.status.toUpperCase(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDateString(String dateStr) {
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    final yesterday = DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 1)));

    if (dateStr == today) return 'Today';
    if (dateStr == yesterday) return 'Yesterday';

    try {
      final parsed = DateFormat('yyyy-MM-dd').parse(dateStr);
      return DateFormat('d MMM yyyy').format(parsed);
    } catch (_) {
      return dateStr;
    }
  }
}
