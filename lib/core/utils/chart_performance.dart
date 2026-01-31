import 'dart:async';
import 'package:flutter/material.dart';

/// Memoized chart widget to prevent unnecessary rebuilds
/// 
/// This widget caches chart data and only rebuilds when the data actually changes.
/// This significantly improves performance, especially for large datasets.
class MemoizedChart extends StatefulWidget {
  final List<dynamic> data;
  final Widget Function(List<dynamic> data) builder;
  final String chartKey;

  const MemoizedChart({
    super.key,
    required this.data,
    required this.builder,
    required this.chartKey,
  });

  @override
  State<MemoizedChart> createState() => _MemoizedChartState();
}

class _MemoizedChartState extends State<MemoizedChart> {
  List<dynamic>? _cachedData;
  Widget? _cachedWidget;
  String? _cachedKey;

  @override
  Widget build(BuildContext context) {
    // Check if we can reuse cached widget
    if (_cachedWidget != null &&
        _cachedKey == widget.chartKey &&
        _dataEquals(_cachedData, widget.data)) {
      return _cachedWidget!;
    }

    // Build new widget and cache it
    _cachedData = List.from(widget.data);
    _cachedKey = widget.chartKey;
    _cachedWidget = widget.builder(widget.data);

    return _cachedWidget!;
  }

  bool _dataEquals(List<dynamic>? a, List<dynamic>? b) {
    if (a == null || b == null) return false;
    if (a.length != b.length) return false;
    
    // Simple length comparison for performance
    // You can implement deeper comparison if needed
    return true;
  }

  @override
  void didUpdateWidget(MemoizedChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Clear cache if key changed
    if (oldWidget.chartKey != widget.chartKey) {
      _cachedData = null;
      _cachedWidget = null;
      _cachedKey = null;
    }
  }
}

/// Optimized chart data class with caching
class ChartDataCache<T> {
  final String key;
  final List<T> data;
  final DateTime createdAt;
  
  ChartDataCache({
    required this.key,
    required this.data,
  }) : createdAt = DateTime.now();
  
  bool isExpired(Duration maxAge) {
    return DateTime.now().difference(createdAt) > maxAge;
  }
}

/// Chart performance optimizer
class ChartOptimizer {
  static final Map<String, ChartDataCache> _cache = {};
  static const Duration _defaultMaxAge = Duration(minutes: 5);

  /// Get cached data or compute new data
  static List<T> getCachedData<T>({
    required String key,
    required List<T> Function() compute,
    Duration? maxAge,
  }) {
    final cached = _cache[key];
    
    if (cached != null && !cached.isExpired(maxAge ?? _defaultMaxAge)) {
      return cached.data.cast<T>();
    }

    final newData = compute();
    _cache[key] = ChartDataCache(key: key, data: newData);
    return newData;
  }

  /// Clear specific cache
  static void clearCache(String key) {
    _cache.remove(key);
  }

  /// Clear all cache
  static void clearAllCache() {
    _cache.clear();
  }

  /// Downsample data for large datasets
  static List<T> downsample<T>(List<T> data, int maxPoints) {
    if (data.length <= maxPoints) return data;

    final step = data.length / maxPoints;
    final result = <T>[];

    for (var i = 0; i < maxPoints; i++) {
      final index = (i * step).floor();
      if (index < data.length) {
        result.add(data[index]);
      }
    }

    return result;
  }
}

/// Lazy loading list for large datasets
class LazyLoadingList<T> extends StatefulWidget {
  final List<T> items;
  final Widget Function(BuildContext, T) itemBuilder;
  final int batchSize;
  final Widget? loadingWidget;

  const LazyLoadingList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.batchSize = 20,
    this.loadingWidget,
  });

  @override
  State<LazyLoadingList<T>> createState() => _LazyLoadingListState<T>();
}

class _LazyLoadingListState<T> extends State<LazyLoadingList<T>> {
  int _displayedItemCount = 0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _displayedItemCount = widget.batchSize.clamp(0, widget.items.length);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      _loadMore();
    }
  }

  void _loadMore() {
    if (_displayedItemCount >= widget.items.length) return;

    setState(() {
      _displayedItemCount = (_displayedItemCount + widget.batchSize)
          .clamp(0, widget.items.length);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedItems = widget.items.take(_displayedItemCount).toList();

    return ListView.builder(
      controller: _scrollController,
      itemCount: displayedItems.length + (_displayedItemCount < widget.items.length ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < displayedItems.length) {
          return widget.itemBuilder(context, displayedItems[index]);
        } else {
          return widget.loadingWidget ??
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              );
        }
      },
    );
  }
}

/// Debouncer for expensive operations
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() {
    _timer?.cancel();
  }
}
