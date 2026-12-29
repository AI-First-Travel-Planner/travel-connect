import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../itinerary/presentation/rd56/rd56_data.dart';
import '../../../itinerary/presentation/rd56/rd56_painter.dart';
import '../../data/rd50_models.dart';
import 'rd50_widgets.dart';

class Rd50PlaceScreen extends StatefulWidget {
  const Rd50PlaceScreen({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onFinish,
  });

  final Rd50Draft draft;
  final ValueChanged<VoidCallback> onChanged;
  final VoidCallback onFinish;

  @override
  State<Rd50PlaceScreen> createState() => _Rd50PlaceScreenState();
}

class _Rd50PlaceScreenState extends State<Rd50PlaceScreen> {
  late final TextEditingController _query;
  late final FocusNode _focus;
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(text: widget.draft.query);
    _focus = FocusNode();
    _query.addListener(_onQuery);
  }

  void _onQuery() {
    final q = _query.text.replaceAll('\n', '');
    if (q != _query.text) {
      _query.value = _query.value.copyWith(
        text: q,
        selection: TextSelection.collapsed(offset: q.length),
      );
    }
    widget.onChanged(() => widget.draft.query = q);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _query.removeListener(_onQuery);
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _use(Rd50Place place) {
    widget.onChanged(() {
      widget.draft.place = place;
      widget.draft.query = '';
      if (place.photo != null && widget.draft.photos.isEmpty) {
        widget.draft.captureCount++;
      }
    });
    Rd50Data.rememberSearch(place.name);
    widget.onFinish();
  }

  void _useHere() => _use(Rd50Data.here);

  void _useCustom(String raw) {
    final name = raw.trim().substring(0, raw.trim().length > 60 ? 60 : raw.trim().length);
    if (name.isEmpty) return;
    _use(Rd50Place(
      name: name,
      address: Rd50Data.pinnedAddress,
      lat: Rd50Data.here.lat,
      lng: Rd50Data.here.lng,
      own: true,
    ));
  }

  Future<void> _openPin() async {
    final result = await Navigator.of(context).push<Rd50Place>(
      MaterialPageRoute<Rd50Place>(builder: (_) => const Rd50PinScreen()),
    );
    if (result != null && mounted) _use(result);
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.draft.query.trim();
    final searching = q.isNotEmpty;
    final results = searching ? Rd50Data.search(q) : const <Rd50Place>[];
    final nearby = Rd50Data.nearby();
    final shown = _showAll ? nearby : nearby.take(searching ? 0 : 6).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.surface.withValues(alpha: 0),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: L10n.back,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          L10n.rd50Where,
          style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpace.s6),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s3),
              child: TextField(
                controller: _query,
                focusNode: _focus,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _focus.unfocus(),
                decoration: InputDecoration(
                  hintText: L10n.rd50SearchHint,
                  labelText: L10n.rd50SearchLabel,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searching
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: L10n.rd50ClearQuery,
                          onPressed: () {
                            _query.clear();
                            _focus.requestFocus();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surfaceVariant,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            if (searching) ...[
              if (results.isNotEmpty) ...[
                for (final p in results)
                  Rd50PlaceTile(
                    place: p,
                    distance: rd50FormatKm(p),
                    onTap: () => _use(p),
                  ),
                const Divider(height: AppSpace.s5),
              ],
              Semantics(
                button: true,
                label: L10n.rd50UseCustom(q),
                child: Material(
                  color: AppOverlay.transparent,
                  child: InkWell(
                    onTap: () => _useCustom(q),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSize.touchMin + 12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                        child: Row(
                          children: [
                            Icon(Icons.add_location_alt_outlined, color: AppColors.primary),
                            const SizedBox(width: AppSpace.s3),
                            Expanded(
                              child: Text(
                                L10n.rd50UseCustom(q),
                                style: AppTypography.body.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (results.isEmpty) ...[
                Padding(
                  padding: const EdgeInsets.all(AppSpace.s5),
                  child: Column(
                    children: [
                      Text(
                        L10n.rd50NoResult,
                        style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: AppSpace.s1),
                      Text(
                        L10n.rd50NoResultBody,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ] else ...[
              if (Rd50Data.searchHistory.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s4, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          L10n.rd50Recent,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Material(
                        color: AppColors.surface.withValues(alpha: 0),
                        child: InkWell(
                          onTap: () => setState(() => Rd50Data.searchHistory.clear()),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.s2,
                              vertical: AppSpace.s1,
                            ),
                            child: Text(
                              L10n.rd50ClearAll,
                              style: AppTypography.bodyMd.copyWith(color: AppColors.primary),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s4, 0),
                    itemCount: Rd50Data.searchHistory.length,
                    separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                    itemBuilder: (_, i) {
                      final item = Rd50Data.searchHistory[i];
                      return Rd50Chip(
                        label: item,
                        icon: Icons.history,
                        onPressed: () {
                          _query.text = item;
                          _focus.requestFocus();
                        },
                      );
                    },
                  ),
                ),
                const Divider(height: AppSpace.s4),
              ],
              _ActionTile(
                icon: Icons.my_location,
                label: L10n.rd50CurrentLocation,
                subtitle: '${Rd50Data.here.name} · ${Rd50Data.addressOf(Rd50Data.here)}',
                onTap: _useHere,
              ),
              _ActionTile(
                icon: Icons.place_outlined,
                label: L10n.rd50PinMap,
                subtitle: L10n.rd50PinHint,
                onTap: _openPin,
              ),
              _ActionTile(
                icon: Icons.calendar_today_outlined,
                label: L10n.rd50TodayPlan,
                subtitle: L10n.rd50TodayPlan,
                onTap: () => _use(Rd50Data.placeNamed('Cầu Rồng') ?? Rd50Data.here),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s4, AppSpace.s1),
                child: Text(
                  L10n.rd50Nearby,
                  style: AppTypography.titleMd.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final p in shown)
                Rd50PlaceTile(
                  place: p,
                  distance: rd50FormatKm(p),
                  onTap: () => _use(p),
                ),
              if (!_showAll && nearby.length > 6)
                AppButton(
                  label: L10n.rd50Expand,
                  variant: AppButtonVariant.text,
                  block: true,
                  onPressed: () => setState(() => _showAll = true),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: AppColors.surface.withValues(alpha: 0),
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 68),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.s4,
                  vertical: AppSpace.s2,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(icon, color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: AppTypography.body.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            subtitle,
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class Rd50PinScreen extends StatefulWidget {
  const Rd50PinScreen({super.key});

  @override
  State<Rd50PinScreen> createState() => _Rd50PinScreenState();
}

class _Rd50PinScreenState extends State<Rd50PinScreen> {
  Rd56Camera _camera = const Rd56Camera(0, 0, 0.44);
  final bool _isSea = false;

  void _pan(DragUpdateDetails d) {
    setState(() {
      _camera = Rd56Camera(
        _camera.x + d.delta.dx,
        _camera.y + d.delta.dy,
        _camera.z,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final trip = Trip(
      id: -1,
      destinations: const [],
      start: DateTime.now(),
      end: DateTime.now(),
    );
    final base = Rd56Data.baseFor(trip);
    final pinX = MediaQuery.sizeOf(context).width / 2;
    final pinY = MediaQuery.sizeOf(context).height / 2 - 60;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.s4,
                vertical: AppSpace.s2,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: L10n.back,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      L10n.rd50MapPinTitle,
                      style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  GestureDetector(
                    onPanUpdate: _pan,
                    onScaleUpdate: (d) {
                      final z = (_camera.z * d.scale).clamp(0.2, 2.0);
                      setState(() => _camera = Rd56Camera(_camera.x, _camera.y, z));
                    },
                    child: SizedBox.expand(
                      child: CustomPaint(
                        painter: Rd56Painter(
                          base: base,
                          camera: _camera,
                          routes: const [],
                          showSmallRoads: _camera.z >= 0.6,
                          isSea: base.sea != null && base.sea!.isNotEmpty && _isSea,
                        ),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                  Positioned.fill(child: Rd56MapLabels(base: base, camera: _camera)),
                  Positioned(
                    left: pinX - 18,
                    top: pinY - 46,
                    child: Icon(
                      Icons.location_on_rounded,
                      size: 36,
                      color: AppColors.error,
                    ),
                  ),
                  Positioned(
                    left: AppSpace.s4,
                    right: AppSpace.s4,
                    bottom: AppSpace.s5,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpace.s4),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            boxShadow: AppShadows.card,
                          ),
                          child: Text(
                            L10n.rd50PinHint,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                        const SizedBox(height: AppSpace.s3),
                        AppButton(
                          label: L10n.rd50PinHere,
                          block: true,
                          onPressed: () => Navigator.of(context).pop(
                            Rd50Place(
                              name: 'Địa điểm đã ghim',
                              address: Rd50Data.pinnedAddress,
                              lat: Rd50Data.here.lat,
                              lng: Rd50Data.here.lng,
                              own: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
