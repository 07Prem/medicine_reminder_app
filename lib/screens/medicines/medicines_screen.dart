import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/medicine.dart';
import '../../providers/medicine_provider.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/app_image_widget.dart';
import 'add_edit_medicine_screen.dart';
import 'medicine_details_screen.dart';

class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({super.key});

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  String _filter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = Provider.of<MedicineProvider>(context);

    if (provider.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'My Medicines',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Filter medicines locally based on search text and status filters
    final filteredMeds = provider.medicines.where((med) {
      final matchesSearch = med.name.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );

      if (_filter == 'Active') {
        return matchesSearch && med.isActive;
      } else if (_filter == 'Inactive') {
        return matchesSearch && !med.isActive;
      }
      return matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Medicines',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingM,
          ),
          child: Column(
            children: [
              // Search Bar
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search medicines...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                ),
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim();
                  });
                },
              ),
              const SizedBox(height: AppConstants.paddingM),

              // Filter Chips
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: AppConstants.paddingS,
                  runSpacing: AppConstants.paddingS,
                  children: [
                    _buildFilterChip('All'),
                    _buildFilterChip('Active'),
                    _buildFilterChip('Inactive'),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.paddingM),

              // Medicines List (Dynamic)
              Expanded(
                child: _buildMedicinesList(theme, provider, filteredMeds),
              ),
            ],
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
        tooltip: 'Add New Medicine',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _filter == label;
    final theme = Theme.of(context);

    return ChoiceChip(
      selected: isSelected,
      label: Text(label),
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _filter = label;
          });
        }
      },
      selectedColor: theme.colorScheme.primary,
      backgroundColor: theme.colorScheme.surface,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : theme.colorScheme.primary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(color: theme.colorScheme.primary, width: 1),
      showCheckmark: false,
    );
  }

  Widget _buildMedicinesList(
    ThemeData theme,
    MedicineProvider provider,
    List<Medicine> filteredMeds,
  ) {
    if (filteredMeds.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.healing_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No matches found'
                  : 'No medicines found',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            if (_searchQuery.isEmpty)
              Text(
                'Add your first medicine to get started.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: filteredMeds.length,
      itemBuilder: (context, index) {
        final med = filteredMeds[index];
        final cachedImage = provider.getCachedImage(med.imagePath);

        return Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
          child: CustomCard(
            onTap: () {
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
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: med.isActive
                        ? theme.colorScheme.primaryContainer.withValues(
                            alpha: 0.5,
                          )
                        : theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.2,
                          ),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: AppImageWidget(
                      image: cachedImage,
                      fit: BoxFit.cover,
                      fallback: Icon(
                        Icons.medication,
                        color: med.isActive
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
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
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: med.isActive
                              ? null
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${med.dosage} • ${med.frequency}',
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
                      med.reminderTimes.isEmpty
                          ? '--:--'
                          : med.reminderTimes.first,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: med.isActive
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      med.isActive ? 'Active' : 'Paused',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: med.isActive
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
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
}
