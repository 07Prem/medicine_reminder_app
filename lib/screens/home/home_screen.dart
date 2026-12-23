import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/datetime_utils.dart';
import '../../providers/medicine_provider.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/responsive_container.dart';
import '../medicines/add_edit_medicine_screen.dart';
import '../medicines/medicine_details_screen.dart';
import '../../core/theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<MedicineProvider>(context);
    final todayStr = DateTimeUtils.formatDate(DateTime.now());

    if (provider.isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),
        ),
      );
    }

    final isLight = theme.brightness == Brightness.light;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isLight ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () => provider.loadData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ResponsiveContainer(
                padding: const EdgeInsets.all(AppConstants.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting and Date Header
                    _buildHeader(theme, todayStr),
                    const SizedBox(height: AppConstants.paddingL),

                    // Today's Progress Card
                    _buildProgressCard(theme, provider),
                    const SizedBox(height: AppConstants.paddingL),

                    // Next Reminder Section
                    _buildNextReminder(context, theme, provider),
                    const SizedBox(height: AppConstants.paddingL),

                    // Today's Medicines Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            "Today's Medicines",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        // Date Selector (simple selector to check other days)
                        TextButton.icon(
                          onPressed: () => _selectDate(context, provider),
                          icon: const Icon(Icons.calendar_month, size: 16),
                          label: Text(
                            DateTimeUtils.isToday(provider.selectedDate)
                                ? 'Today'
                                : DateFormat(
                                    'dd MMM',
                                  ).format(provider.selectedDate),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.paddingS),

                    // Today's Medicines List (Dynamic)
                    _buildMedicinesList(context, theme, provider),
                  ],
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: null,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddEditMedicineScreen(),
              ),
            );
          },
          tooltip: 'Quick Add Medicine',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, String todayStr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/logo.jpg',
                height: 48,
                width: 48,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Medicine Reminder App',
                  maxLines: 1,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary, // Terracotta primary color
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          todayStr,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard(ThemeData theme, MedicineProvider provider) {
    final progress = provider.todayProgress;
    final int percentage = (progress.isNaN ? 0.0 : progress * 100).toInt();
    final isLight = theme.brightness == Brightness.light;
    final startColor = isLight
        ? const Color(0xFFB85C38)
        : const Color(0xFFD47A55);
    final endColor = isLight
        ? const Color(0xFFD98B68)
        : const Color(0xFFE09A78);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [startColor, endColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: startColor.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Row(
            children: [
              // Animated Circular Progress Indicator
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: progress.isNaN ? 0.0 : progress,
                ),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                builder: (context, value, child) {
                  final animatedPct = (value * 100).toInt();
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 70,
                        height: 70,
                        child: CircularProgressIndicator(
                          value: value,
                          strokeWidth: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Text(
                        '$animatedPct%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(width: AppConstants.paddingM),
              // Progress text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Today's Progress",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      provider.totalCount == 0
                          ? "No medicines scheduled for today"
                          : "${provider.takenCount} of ${provider.totalCount} medicines taken ($percentage% complete)",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextReminder(
    BuildContext context,
    ThemeData theme,
    MedicineProvider provider,
  ) {
    final next = provider.nextUpcomingReminder;
    final isLight = theme.brightness == Brightness.light;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "NEXT REMINDER",
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: AppConstants.paddingS),
        if (next == null)
          CustomCard(
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: theme.colorScheme.primary,
                  size: 28,
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Text(
                    "All caught up! No upcoming reminders for today.",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          CustomCard(
            onTap: () {
              final matches = provider.medicines.where(
                (m) => m.id == next.medicineId,
              );
              if (matches.isEmpty) return;
              final med = matches.first;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MedicineDetailsScreen(medicine: med),
                ),
              );
            },
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppConstants.paddingM),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.tertiary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.watch_later_outlined,
                    color: theme.colorScheme.tertiary,
                    size: AppConstants.iconSizeL,
                  ),
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        next.medicineName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        next.dosage,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.notifications_active_outlined,
                            size: 14,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              DateTimeUtils.formatTimeOfDay(
                                DateTimeUtils.stringToTime(next.scheduledTime),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: [
                        isLight
                            ? const Color(0xFFB85C38)
                            : const Color(0xFFD47A55),
                        isLight
                            ? const Color(0xFFD98B68)
                            : const Color(0xFFE09A78),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: ElevatedButton(
                    onPressed: () => provider.recordIntakeStatus(next, 'taken'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'TAKE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildMedicinesList(
    BuildContext context,
    ThemeData theme,
    MedicineProvider provider,
  ) {
    final list = provider.todayIntakes;

    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.spa_outlined,
                size: 64,
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.4,
                ),
              ),
              const SizedBox(height: AppConstants.paddingM),
              Text(
                "No medicines scheduled",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Add your first medicine to receive reminders.",
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.7,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: list.map((intake) {
        Color statusColor;
        IconData statusIcon;

        switch (intake.status) {
          case 'taken':
            statusColor = AppTheme.getSuccessColor(context);
            statusIcon = Icons.check_circle;
            break;
          case 'skipped':
            statusColor = AppTheme.getWarningColor(context);
            statusIcon = Icons.remove_circle;
            break;
          case 'missed':
            statusColor = theme.colorScheme.error;
            statusIcon = Icons.cancel;
            break;
          default:
            statusColor = theme.colorScheme.primary;
            statusIcon = Icons.radio_button_unchecked;
        }

        final time = DateTimeUtils.stringToTime(intake.scheduledTime);

        return Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
          child: CustomCard(
            onTap: () {
              final matches = provider.medicines.where(
                (m) => m.id == intake.medicineId,
              );
              if (matches.isEmpty) return;
              final med = matches.first;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MedicineDetailsScreen(medicine: med),
                ),
              );
            },
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingM,
              vertical: AppConstants.paddingS,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.medication_outlined,
                  color: theme.colorScheme.primary.withValues(alpha: 0.7),
                  size: 28,
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        intake.medicineName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: intake.status == 'taken'
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Text(
                        '${intake.dosage} • ${DateTimeUtils.formatTimeOfDay(time)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                // Action Buttons for logging intake
                if (intake.status == 'pending' ||
                    intake.status == 'missed') ...[
                  IconButton(
                    icon: Icon(
                      Icons.check_circle_outline,
                      color: AppTheme.getSuccessColor(context),
                    ),
                    onPressed: () =>
                        provider.recordIntakeStatus(intake, 'taken'),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.remove_circle_outline,
                      color: AppTheme.getWarningColor(context),
                    ),
                    onPressed: () =>
                        provider.recordIntakeStatus(intake, 'skipped'),
                  ),
                ] else ...[
                  // Allow resetting status back to pending
                  TextButton.icon(
                    onPressed: () =>
                        provider.recordIntakeStatus(intake, 'pending'),
                    icon: Icon(statusIcon, color: statusColor, size: 16),
                    label: Text(
                      intake.status.toUpperCase(),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    MedicineProvider provider,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      provider.loadIntakesForDate(picked);
    }
  }
}
