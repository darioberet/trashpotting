import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n.dart';
import '../models/trashpot_report.dart';
import '../repositories/admin_repository.dart';
import '../routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../widgets/paged_list.dart';
import '../widgets/report_card.dart';
import '../widgets/tab_header.dart';

/// Admin: tutte le segnalazioni, dalla più recente, 20 alla volta, con i
/// filtri per stato. Il tocco apre il dettaglio (con le azioni admin).
class AdminTrashpotScreen extends StatefulWidget {
  AdminTrashpotScreen({super.key, AdminRepository? repository})
    : _repository = repository ?? FirestoreAdminRepository();

  final AdminRepository _repository;

  @override
  State<AdminTrashpotScreen> createState() => _AdminTrashpotScreenState();
}

class _AdminTrashpotScreenState extends State<AdminTrashpotScreen> {
  AdminReportFilter _filter = AdminReportFilter.tutte;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackHeader(title: context.l10n.adminAllTrashpots),
              _FilterPills(
                selected: _filter,
                onSelected: (f) => setState(() => _filter = f),
              ),
              Expanded(
                child: PagedList<TrashpotReport>(
                  // Nuovo filtro = elenco da capo.
                  key: ValueKey(_filter),
                  fetch: (cursor) => widget._repository.fetchReports(
                    filter: _filter,
                    cursor: cursor,
                  ),
                  emptyIcon: AppIcons.place,
                  emptyTitle: context.l10n.adminNoReports,
                  emptyMessage: context.l10n.adminNoReportsForFilter,
                  itemBuilder: (context, report) => ReportCard(
                    report: report,
                    onTap: () =>
                        context.push('${AppRoutes.reportDetail}/${report.id}'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPills extends StatelessWidget {
  const _FilterPills({required this.selected, required this.onSelected});

  final AdminReportFilter selected;
  final ValueChanged<AdminReportFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          for (final f in AdminReportFilter.values) ...[
            if (f != AdminReportFilter.values.first) const SizedBox(width: 8),
            _Pill(
              label: f.label,
              selected: f == selected,
              onTap: () => onSelected(f),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.greenBrand : Colors.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.greenBrand : AppColors.mintBorder,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.greenDark,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
