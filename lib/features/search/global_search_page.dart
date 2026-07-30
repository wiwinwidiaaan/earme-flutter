import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../models/dictionary_entry.dart';
import '../../services/earme_api.dart';
import '../entry/video_player_sheet.dart';

/// Search across the whole dictionary (not scoped to a single category),
/// reached from the search bar on the home page.
class GlobalSearchPage extends StatefulWidget {
  const GlobalSearchPage({super.key});

  @override
  State<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _GlobalSearchPageState extends State<GlobalSearchPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;

  String _query = '';
  bool _loading = false;
  String? _error;
  List<DictionaryEntry> _results = [];

  @override
  void initState() {
    super.initState();
    // Open with the keyboard already up — this page exists to be typed into.
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    setState(() => _query = trimmed);
    if (trimmed.isEmpty) {
      setState(() {
        _results = [];
        _loading = false;
        _error = null;
      });
      return;
    }
    _debounce =
        Timer(const Duration(milliseconds: 350), () => _search(trimmed));
  }

  Future<void> _search(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await EarmeApi.instance.getEntries(search: query);
      if (!mounted || query != _query) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || query != _query) return;
      setState(() {
        _error = 'Gagal memuat hasil pencarian.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          focusNode: _focusNode,
          onChanged: _onChanged,
          style: AppText.body.copyWith(fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: 'Cari kosakata isyarat...',
            hintStyle: AppText.body.copyWith(color: AppColors.textSecondary),
            border: InputBorder.none,
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => _onChanged(_controller.text = ''),
                  )
                : null,
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_query.isEmpty) {
      return _CenteredHint(
        icon: Icons.travel_explore_rounded,
        message: 'Ketik untuk mencari kosakata dari seluruh kategori.',
      );
    }
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.clay));
    }
    if (_error != null) {
      return _CenteredHint(icon: Icons.cloud_off_rounded, message: _error!);
    }
    if (_results.isEmpty) {
      return _CenteredHint(
        icon: Icons.search_off_rounded,
        message: 'Tidak ditemukan "$_query".',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: _results.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final entry = _results[index];
        return Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => VideoPlayerSheet(entry: entry),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.clayLight,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(Icons.play_arrow_rounded,
                        color: AppColors.clayDark),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(entry.term,
                        style:
                            AppText.body.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CenteredHint extends StatelessWidget {
  final IconData icon;
  final String message;
  const _CenteredHint({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: AppSpacing.md),
            Text(message,
                style: AppText.bodyMuted, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
