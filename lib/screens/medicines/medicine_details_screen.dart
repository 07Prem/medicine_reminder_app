import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/medicine.dart';
import '../../providers/medicine_provider.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/app_image_widget.dart';
import 'add_edit_medicine_screen.dart';
class MedicineDetailsScreen extends StatelessWidget {
  final Medicine medicine;

  const MedicineDetailsScreen({super.key, required this.medicine});

  // Confirm delete dialog
  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Delete Medicine?'),
          content: Text('Are you sure you want to permanently delete "${medicine.name}"? This will cancel all scheduled reminders, delete its photos, and erase all intake logs.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () async {
                final provider = Provider.of<MedicineProvider>(context, listen: false);
                await provider.deleteMedicine(medicine.id);
                if (context.mounted) {
                  Navigator.pop(ctx); // Close dialog
                  Navigator.pop(context); // Close details page
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Watch the medicine list from provider to support dynamic updates if edited
    final provider = Provider.of<MedicineProvider>(context);
    final med = provider.medicines.firstWhere((m) => m.id == medicine.id, orElse: () => medicine);

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            'Medicine Details',
            maxLines: 1,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditMedicineScreen(medicine: med),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Medicine Banner card (Header styling with Photo support)
                _buildMedHeaderCard(theme, provider, med),
                const SizedBox(height: AppConstants.paddingM),

                // Reminders Toggle State Card
                _buildActiveStatusCard(context, theme, med),
                const SizedBox(height: AppConstants.paddingM),

                // Schedule Details Card
                _buildScheduleCard(theme, med),
                const SizedBox(height: AppConstants.paddingM),

                // Additional details card (Notes, instructions, quantities)
                _buildExtraDetailsCard(theme, med),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMedHeaderCard(ThemeData theme, MedicineProvider provider, Medicine med) {
    final cachedImage = provider.getCachedImage(med.imagePath);

    return CustomCard(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.15),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: AppImageWidget(
                image: cachedImage,
                fit: BoxFit.cover,
                fallback: Icon(
                  Icons.medication,
                  color: theme.colorScheme.primary,
                  size: 36,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppConstants.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  med.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${med.dosage} • ${med.type}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveStatusCard(BuildContext context, ThemeData theme, Medicine med) {
    return CustomCard(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  med.isActive ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
                  color: med.isActive ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.isActive ? 'Reminders Active' : 'Reminders Paused',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        med.isActive ? 'You will receive scheduled alerts' : 'No alerts will be triggered',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: med.isActive,
            onChanged: (val) {
              Provider.of<MedicineProvider>(context, listen: false).toggleMedicineActive(med);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(ThemeData theme, Medicine med) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_month, color: theme.colorScheme.primary),
              const SizedBox(width: AppConstants.paddingS),
              Expanded(
                child: Text(
                  'Schedule Details',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildInfoRow('Frequency', med.frequency),
          const SizedBox(height: 12),
          _buildInfoRow('Reminder Times', med.reminderTimes.join(', ')),
          const SizedBox(height: 12),
          _buildInfoRow('Start Date', DateFormat('dd MMMM yyyy').format(med.startDate)),
          const SizedBox(height: 12),
          _buildInfoRow('End Date', DateFormat('dd MMMM yyyy').format(med.endDate)),
        ],
      ),
    );
  }

  Widget _buildExtraDetailsCard(ThemeData theme, Medicine med) {
    final hasInstructions = med.instructions != null && med.instructions!.isNotEmpty;
    final hasQuantity = med.quantity != null;
    final hasNotes = med.notes != null && med.notes!.isNotEmpty;

    if (!hasInstructions && !hasQuantity && !hasNotes) {
      return const SizedBox.shrink();
    }

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.assignment_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: AppConstants.paddingS),
              Expanded(
                child: Text(
                  'Additional Information',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          if (hasInstructions) ...[
            _buildInfoRow('Instructions', med.instructions!),
            const SizedBox(height: 12),
          ],
          if (hasQuantity) ...[
            _buildInfoRow('Remaining Quantity', '${med.quantity} ${med.type}s'),
            const SizedBox(height: 12),
          ],
          if (hasNotes) ...[
            Text(
              'Notes',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              med.notes!,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
