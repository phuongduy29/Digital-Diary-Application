import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:memorygarden/models/diary_entry.dart';
import 'package:memorygarden/providers/diary_provider.dart';
import 'package:memorygarden/providers/auth_provider.dart';
import 'package:memorygarden/widgets/custom_app_bar.dart';
import 'package:memorygarden/widgets/plant_growth_animation.dart';
import 'package:memorygarden/widgets/loading_animation.dart';
import 'package:memorygarden/widgets/error_widget.dart';
import 'package:memorygarden/widgets/custom_dialogs.dart';
import 'package:memorygarden/utils/constants.dart';
import 'package:memorygarden/utils/app_utils.dart';
import 'package:memorygarden/screens/diary_entry_screen.dart';


class GardenScreen extends StatefulWidget {
  const GardenScreen({super.key});

  @override
  State<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends State<GardenScreen> {
  final _scrollController = ScrollController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final diaryProvider = Provider.of<DiaryProvider>(context, listen: false);
    await diaryProvider.loadEntries();
  }

  void _navigateToProfile() {
    Navigator.pushNamed(context, '/profile');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (!authProvider.isAuthenticated) {
          return const Center(
            child: Text('Please login to view your garden'),
          );
        }

        return Scaffold(
          body: Stack(
            children: [
              // Garden Background
              _buildBackground(),

              // Main Content
              SafeArea(
                child: Column(
                  children: [
                    // Custom App Bar
                    _buildAppBar(authProvider),

                    // Garden Content
                    Expanded(
                      child: Consumer<DiaryProvider>(
                        builder: (context, diaryProvider, child) {
                          if (diaryProvider.isLoading) {
                            return const LoadingAnimation(
                              message: 'Tending to your garden...',
                            );
                          }

                          if (diaryProvider.error != null) {
                            return CustomErrorWidget(
                              message: 'Failed to load your garden',
                              details: diaryProvider.error,
                              onRetry: _loadEntries,
                            );
                          }

                          final entries = _isSearching
                              ? diaryProvider.searchEntries(_searchQuery)
                              : diaryProvider.sortedEntries;

                          if (entries.isEmpty) {
                            return _buildEmptyGarden();
                          }

                          return _buildGardenGrid(entries);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: _buildFAB(),
        );
      },
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(AppConstants.gardenBackgrounds.first),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.2),
            BlendMode.darken,
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(AuthProvider authProvider) {
    return _isSearching
        ? SearchAppBar(
            onSearch: (query) {
              setState(() => _searchQuery = query);
            },
            onClear: () {
              setState(() {
                _isSearching = false;
                _searchQuery = '';
              });
            },
          )
        : GardenAppBar(
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                color: Colors.white,
                onPressed: () => setState(() => _isSearching = true),
              ),
              IconButton(
                icon: const Icon(Icons.analytics_outlined),
                color: Colors.white,
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppConstants.statisticsRoute,
                ),
              ),
              GestureDetector(
                onTap: _navigateToProfile,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundImage: authProvider.user?.photoURL != null
                        ? NetworkImage(authProvider.user!.photoURL!)
                        : const AssetImage('assets/images/default_avatar.png')
                            as ImageProvider,
                  ),
                ),
              ),
            ],
          );
  }

  Widget _buildEmptyGarden() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '🌱',
            style: TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 16),
          Text(
            'Your garden is empty',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              shadows: [
                Shadow(
                  offset: const Offset(1, 1),
                  blurRadius: 3,
                  color: Colors.black.withOpacity(0.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Plant your first memory!',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.8),
              shadows: [
                Shadow(
                  offset: const Offset(1, 1),
                  blurRadius: 2,
                  color: Colors.black.withOpacity(0.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGardenGrid(List<DiaryEntry> entries) {
    return RefreshIndicator(
      onRefresh: _loadEntries,
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: AppUtils.getGridColumnCount(context),
          childAspectRatio: 1,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          return GestureDetector(
            onTap: () => _showMemoryDetails(entry),
            onLongPress: () => _showMemoryOptions(entry),
            child: Hero(
              tag: 'memory_${entry.id}',
              child: PlantGrowthAnimation(
                entry: entry,
                isNew: index == 0 && entries.length > 1,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: () async {
        final result = await Navigator.pushNamed(
          context,
          AppConstants.diaryEntryRoute,
        );
        if (result == true) {
          _loadEntries();
        }
      },
      child: const Icon(Icons.add),
    );
  }

  Future<void> _showMemoryDetails(DiaryEntry entry) async {
  // 1) Push sang screen chi tiết với đối tượng entry
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => DiaryEntryScreen(diaryEntry: entry),
    ),
  );
  // 2) Nếu người dùng lưu/sửa rồi pop với true, ta reload danh sách
  if (result == true) {
    await _loadEntries();
  }
}


  Future<void> _showMemoryOptions(DiaryEntry entry) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.visibility, color: Colors.blue),
            title: const Text('View Details'),
            onTap: () => Navigator.pop(context, 'view'),
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete Memory'),
            onTap: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
    );

    if (result == null) return;

    if (!mounted) return;

    switch (result) {
      case 'view':
        await _showMemoryDetails(entry);
        break;
      case 'delete':
        final confirm = await CustomDialogs.showDeleteConfirmationDialog(context);
        if (confirm && mounted) {
          final diaryProvider = Provider.of<DiaryProvider>(
            context,
            listen: false,
          );
          await diaryProvider.deleteEntry(entry);
          if (mounted) {
            AppUtils.showSuccessSnackBar(
              context,
              'Memory deleted successfully',
            );
          }
        }
        break;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}