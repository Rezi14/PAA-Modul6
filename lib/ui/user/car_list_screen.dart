import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../providers/car_provider.dart';
import '../widgets/car_card.dart';
import '../widgets/custom_button.dart';
import 'car_detail_screen.dart';

class CarListScreen extends StatefulWidget {
  const CarListScreen({super.key});

  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  final _searchController = TextEditingController();

  final List<String> _carTypes = [
    'semua',
    'sedan',
    'suv',
    'mpv',
    'hatchback',
    'pickup',
    'van',
  ];
  String _activeType = 'semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Consumer<CarProvider>(
          builder: (context, provider, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter Pencarian',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accent,
                        ),
                      ),
                      Icon(Icons.tune_rounded, color: AppColors.accent),
                    ],
                  ),
                  const Divider(height: 24, color: Color(0x15FFFFFF)),

                  // Transmission Filter
                  const Text(
                    'Transmisi',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildFilterOption(
                        context: context,
                        label: 'Semua',
                        isSelected: provider.selectedTransmission == null,
                        onTap: () => provider.setTransmission(null),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterOption(
                        context: context,
                        label: 'Manual',
                        isSelected: provider.selectedTransmission == 'manual',
                        onTap: () => provider.setTransmission('manual'),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterOption(
                        context: context,
                        label: 'Automatic',
                        isSelected:
                            provider.selectedTransmission == 'automatic',
                        onTap: () => provider.setTransmission('automatic'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Availability Filter
                  const Text(
                    'Ketersediaan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildFilterOption(
                        context: context,
                        label: 'Tampilkan Semua',
                        isSelected: provider.isAvailableOnly == null,
                        onTap: () => provider.setAvailableOnly(null),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterOption(
                        context: context,
                        label: 'Hanya Tersedia',
                        isSelected: provider.isAvailableOnly == true,
                        onTap: () => provider.setAvailableOnly(true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () {
                            provider.clearFilters();
                            setState(() {
                              _activeType = 'semua';
                              _searchController.clear();
                            });
                            Navigator.of(context).pop();
                          },
                          child: const Text(
                            'Reset',
                            style: TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Terapkan',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterOption({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.accent : const Color(0x15FFFFFF),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : AppColors.textPrimary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MOBIL KAMI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: AppColors.textPrimary),
            onPressed: _showFilterModal,
          ),
        ],
      ),
      body: Consumer<CarProvider>(
        builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search & Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => provider.setSearchQuery(v),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  cursorColor: AppColors.accent,
                  decoration: InputDecoration(
                    hintText: 'Cari pabrikan atau nama mobil...',
                    hintStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear_rounded,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0x15FFFFFF),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.accent,
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              ),

              // Horizontal Category Chips
              Container(
                height: 52,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _carTypes.length,
                  itemBuilder: (ctx, index) {
                    final type = _carTypes[index];
                    final bool isActive = _activeType == type;

                    return Padding(
                      padding: const EdgeInsets.only(
                        right: 8.0,
                        top: 6,
                        bottom: 6,
                      ),
                      child: ActionChip(
                        label: Text(type.toUpperCase()),
                        labelStyle: TextStyle(
                          color: isActive
                              ? Colors.black
                              : AppColors.textPrimary,
                          fontWeight: isActive
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 10,
                          letterSpacing: 0.5,
                        ),
                        onPressed: () {
                          setState(() {
                            _activeType = type;
                          });
                          provider.setType(type == 'semua' ? null : type);
                        },
                        backgroundColor: isActive
                            ? AppColors.accent
                            : AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: isActive
                              ? AppColors.accent
                              : const Color(0x11FFFFFF),
                          width: 1,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Fleet list
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.accent,
                          ),
                        ),
                      )
                    : provider.errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                size: 48,
                                color: AppColors.error,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                provider.errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              CustomButton(
                                text: 'Coba Lagi',
                                width: 140,
                                height: 40,
                                onPressed: () => provider.fetchCars(),
                              ),
                            ],
                          ),
                        ),
                      )
                    : provider.cars.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.directions_car_rounded,
                              size: 64,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Tidak ada mobil yang cocok',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Coba bersihkan filter atau ganti kata pencarian',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () {
                                provider.clearFilters();
                                setState(() {
                                  _activeType = 'semua';
                                  _searchController.clear();
                                });
                              },
                              child: const Text(
                                'Bersihkan Filter',
                                style: TextStyle(color: AppColors.accent),
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => provider.fetchCars(),
                        color: AppColors.accent,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: provider.cars.length,
                          itemBuilder: (ctx, index) {
                            final car = provider.cars[index];
                            return CarCard(
                              car: car,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        CarDetailScreen(carId: car.id),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
