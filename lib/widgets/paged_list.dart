import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../repositories/admin_repository.dart';
import '../theme/app_icons.dart';
import 'app_button.dart';
import 'state_message.dart';

/// Elenco a pagine (pannello admin): carica la prima pagina, poi "Carica
/// altri" in fondo. Per ricominciare (es. cambio filtro) basta cambiare la
/// `key` del widget.
class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    required this.fetch,
    required this.itemBuilder,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  final Future<AdminPage<T>> Function(Object? cursor) fetch;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;

  @override
  State<PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends State<PagedList<T>> {
  final _items = <T>[];
  Object? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.fetch(_cursor);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _cursor = page.cursor;
        _hasMore = page.hasMore;
      });
    } catch (e, st) {
      debugPrint('PagedList: caricamento non riuscito: $e\n$st');
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      if (_error != null) {
        return StateMessage(
          icon: AppIcons.offline,
          title: context.l10n.profileListUnavailable,
          message: context.l10n.profileCheckConnection,
          actionLabel: context.l10n.commonRetry,
          actionIcon: AppIcons.refresh,
          onAction: _loadMore,
        );
      }
      if (_loading || _hasMore) {
        return const Center(child: CircularProgressIndicator());
      }
      return StateMessage(
        icon: widget.emptyIcon,
        title: widget.emptyTitle,
        message: widget.emptyMessage,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: _items.length + (_hasMore || _error != null ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        if (i < _items.length) return widget.itemBuilder(context, _items[i]);
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Center(
            child: AppButton(
              label: _error != null
                  ? context.l10n.commonRetry
                  : context.l10n.profileLoadMore,
              icon: _error != null ? AppIcons.refresh : AppIcons.dropdown,
              variant: AppButtonVariant.secondary,
              height: 48,
              expand: false,
              loading: _loading,
              onPressed: _loadMore,
            ),
          ),
        );
      },
    );
  }
}
