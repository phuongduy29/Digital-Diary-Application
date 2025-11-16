import 'package:flutter/material.dart';
import 'package:memorygarden/utils/constants.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;
  final Widget? leading;
  final double elevation;
  final Color? backgroundColor;
  final bool centerTitle;
  final PreferredSizeWidget? bottom;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBackButton = true,
    this.leading,
    this.elevation = 0,
    this.backgroundColor,
    this.centerTitle = true,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: _buildTitle(context),
      leading: _buildLeading(context),
      actions: _buildActions(context),
      elevation: elevation,
      backgroundColor: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      centerTitle: centerTitle,
      bottom: bottom,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.green.withOpacity(0.1),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.green.shade700,
            shadows: [
              Shadow(
                offset: const Offset(1, 1),
                blurRadius: 2,
                color: Colors.black.withOpacity(0.2),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget? _buildLeading(BuildContext context) {
    if (leading != null) return leading;
    if (!showBackButton) return null;

    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new),
      color: Colors.green.shade700,
      onPressed: () => Navigator.of(context).pop(),
    );
  }

  List<Widget>? _buildActions(BuildContext context) {
    if (actions == null) return null;

    return [
      ...actions!,
      const SizedBox(width: 8), // Add some padding at the end
    ];
  }

  @override
  Size get preferredSize => Size.fromHeight(
    kToolbarHeight + (bottom?.preferredSize.height ?? 0),
  );
}

class GardenAppBar extends CustomAppBar {
  GardenAppBar({
    super.key,
    List<Widget>? actions,
  }) : super(
          title: AppConstants.appName,
          showBackButton: false,
          actions: actions ??
              [
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.analytics_outlined),
                    color: Colors.green.shade700,
                    onPressed: () {
                      Navigator.pushNamed(context, AppConstants.statisticsRoute);
                    },
                  ),
                ),
              ],
        );
}


class DiaryEntryAppBar extends CustomAppBar {
  DiaryEntryAppBar({
    super.key,
    required VoidCallback onSave,
    bool isSaving = false,
  }) : super(
    title: 'Plant a New Memory',
    actions: [
      if (!isSaving)
        IconButton(
          icon: const Icon(Icons.check),
          color: Colors.green.shade700,
          onPressed: onSave,
        ),
      if (isSaving)
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.green.shade700,
              ),
            ),
          ),
        ),
    ],
  );
}

class StatisticsAppBar extends CustomAppBar {
  StatisticsAppBar({
    super.key,
    required TabController tabController,
  }) : super(
    title: 'Memory Analytics',
    bottom: TabBar(
      controller: tabController,
      tabs: const [
        Tab(text: 'Emotion Chart'),
        Tab(text: 'Memory Mosaic'),
      ],
      labelColor: Colors.green.shade700,
      unselectedLabelColor: Colors.grey,
      indicatorColor: Colors.green.shade700,
      indicatorWeight: 3,
    ),
  );
}

class SearchAppBar extends StatefulWidget implements PreferredSizeWidget {
  final Function(String) onSearch;
  final VoidCallback? onClear;
  final String hint;

  const SearchAppBar({
    super.key,
    required this.onSearch,
    this.onClear,
    this.hint = 'Search memories...',
  });

  @override
  State<SearchAppBar> createState() => _SearchAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _SearchAppBarState extends State<SearchAppBar> {
  final TextEditingController _controller = TextEditingController();
  bool _showClear = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {
        _showClear = _controller.text.isNotEmpty;
      });
      widget.onSearch(_controller.text);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: TextField(
        controller: _controller,
        decoration: InputDecoration(
          hintText: widget.hint,
          border: InputBorder.none,
          hintStyle: TextStyle(color: Colors.green.shade200),
          prefixIcon: Icon(
            Icons.search,
            color: Colors.green.shade700,
          ),
          suffixIcon: _showClear
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  color: Colors.green.shade700,
                  onPressed: () {
                    _controller.clear();
                    if (widget.onClear != null) {
                      widget.onClear!();
                    }
                  },
                )
              : null,
        ),
        style: TextStyle(
          color: Colors.green.shade700,
          fontSize: 16,
        ),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
    );
  }
}