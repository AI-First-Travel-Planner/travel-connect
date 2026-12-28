import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/location/location_consent.dart';
import 'launch_store.dart';

/// Nối [locationConsentProvider] với [LaunchStore.locationOn] hai chiều. Đặt ngay dưới [LaunchScope].
/// Cờ có giá trị sau khung hình đầu: màn đọc quyền lúc dựng phải nghe [locationConsentProvider] để đọc lại.
class LocationConsentSync extends ConsumerStatefulWidget {
  const LocationConsentSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LocationConsentSync> createState() => _LocationConsentSyncState();
}

class _LocationConsentSyncState extends ConsumerState<LocationConsentSync> {
  late LaunchScope _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = LaunchScope.maybeOf(context)!;
    // Riverpod không cho đổi provider trong lúc dựng cây.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(locationConsentProvider.notifier).set(_scope.store.locationOn);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(locationConsentProvider, (_, on) {
      if (_scope.store.locationOn == on) return;
      _scope.store.locationOn = on;
      _scope.onChanged?.call();
    });
    return widget.child;
  }
}
