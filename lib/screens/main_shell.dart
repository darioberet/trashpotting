import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../routes.dart';
import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import 'classifica_screen.dart';
import 'mappa_screen.dart';
import 'profilo_screen.dart';
import '../theme/app_icons.dart';
import '../widgets/install_banner.dart';

/// Contenitore principale: tab Mappa, Classifica, Profilo. Segnala si apre a
/// tutto schermo dal pulsante giallo nella barra in basso.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index;

  void _selectTab(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  int _normalizedIndex(int value) => value.clamp(0, 2);

  @override
  void initState() {
    super.initState();
    _index = _normalizedIndex(widget.initialIndex);
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _index = _normalizedIndex(widget.initialIndex);
    }
  }

  /// Una sola tab alla volta nel tree: [IndexedStack] teneva tutte le schermate
  /// (inclusa [GoogleMap]) montate insieme e su Android creava più platform view
  /// e layout fragili. Qui la mappa esiste solo quando la tab Mappa è selezionata.
  Widget _bodyForTab(int i) {
    return switch (i) {
      0 => const MappaScreen(),
      1 => ClassificaScreen(),
      _ => const ProfiloScreen(),
    };
  }

  Widget _bottomNavBar(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      color: AppColors.forest,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: 80,
        child: Row(
          children: [
            for (final (i, item) in _navItems(context).indexed) ...[
              // Segnala tra Classifica e Profilo: a destra del centro, dove
              // arriva il pollice.
              if (i == 2)
                Expanded(
                  child: _SegnalaNavButton(
                    onTap: () => context.push(AppRoutes.segnala),
                  ),
                ),
              Expanded(
                child: _NavBarItem(
                  icon: item.icon,
                  activeIcon: item.activeIcon,
                  label: item.label,
                  selected: _index == i,
                  onTap: () => _selectTab(i),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static List<({IconData icon, IconData activeIcon, String label})> _navItems(
    BuildContext context,
  ) => [
    (
      icon: AppIcons.map,
      activeIcon: AppIcons.mapActive,
      label: context.l10n.mapNavMap,
    ),
    (
      icon: AppIcons.leaderboard,
      activeIcon: AppIcons.leaderboardActive,
      label: context.l10n.mapNavLeaderboard,
    ),
    (
      icon: AppIcons.profile,
      activeIcon: AppIcons.profileActive,
      label: context.l10n.mapNavProfile,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(child: _bodyForTab(_index)),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [const InstallBanner(), _bottomNavBar(context)],
      ),
    );
  }
}

/// Segnala è l'azione principale dell'app: cerchio giallo in rilievo nella
/// barra in basso (da tutte le schede), con il bollino "+1" dei punti. Sta
/// nella barra e non sopra la lista della Mappa, così non copre niente.
class _SegnalaNavButton extends StatelessWidget {
  const _SegnalaNavButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.mapNavReportSemantics,
      excludeSemantics: true,
      child: InkResponse(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        radius: 44,
        highlightColor: Colors.transparent,
        splashColor: Colors.white.withAlpha(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Alto come la pillola delle altre voci (32), così le etichette
            // restano allineate; il pulsante (44) sporge verso l'alto.
            SizedBox(
              height: 32,
              child: OverflowBox(
                maxHeight: 44,
                alignment: Alignment.bottomCenter,
                child: _segnalaIcon(),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.mapNavReport,
              style: const TextStyle(
                fontSize: 11,
                height: 15 / 11,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _segnalaIcon() => Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        width: 48,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.yellow,
          borderRadius: BorderRadius.circular(16),
          // Bordo inferiore più scuro, come AppButton.
          boxShadow: const [
            BoxShadow(color: AppColors.yellowEdge, offset: Offset(0, 3)),
          ],
        ),
        child: const Icon(
          AppIcons.addPlace,
          size: 24,
          color: AppColors.onYellow,
        ),
      ),
      Positioned(
        top: -6,
        right: -12,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.forest, width: 2),
          ),
          child: const Text(
            '+1',
            style: TextStyle(
              fontSize: 10,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ),
    ],
  );
}

/// Voce della bottom bar: su verde foresta, la voce attiva ha l'icona in una
/// pillola gialla e l'etichetta bianca.
class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      selected: selected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 44,
        highlightColor: Colors.transparent,
        splashColor: Colors.white.withAlpha(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: 64,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.yellow : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                selected ? activeIcon : icon,
                size: 22,
                color: selected ? AppColors.onYellow : AppColors.mintText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                height: 15 / 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? Colors.white : AppColors.mintText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
