import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LicensesView extends ConsumerStatefulWidget {
  const LicensesView({super.key});

  @override
  ConsumerState<LicensesView> createState() => _LicensesViewState();
}

class _LicensesViewState extends ConsumerState<LicensesView> {
  late final _licenses = LicenseRegistry.licenses.toList();

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    return Scaffold(
      title: l.disclaimerLicenseTitle,
      body: FutureBuilder<List<LicenseEntry>>(
        future: _licenses,
        builder: (context, snapshot) {
          final entries = snapshot.data ?? const <LicenseEntry>[];
          return ListView.builder(
            padding: context.listInsets.page().copyWith(
              top: context.contentTopPadding,
              bottom: 32 + context.bottomInset,
            ),
            itemCount: entries.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  children: [
                    _DeveloperModeDetector(
                      onEnterDeveloperMode: () {
                        ref.read(appSettingProvider.notifier).update(
                          (state) => state.copyWith(developerMode: true),
                        );
                        dialogs.showBanner(
                          l.developerModeEnableTip,
                          level: BannerLevel.success,
                        );
                      },
                      child: Image.asset('assets/images/icon.png', width: 68),
                    ),
                    const Text('MONEX Flow · MoQiu / FlClash · chen08209'),
                    Text(l.disclaimerLicenseContent),
                    if (snapshot.hasError) Text(snapshot.error.toString()),
                  ],
                );
              }
              final entry = entries[index - 1];
              return Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text([
                  entry.packages.join(', '),
                  for (final paragraph in entry.paragraphs) paragraph.text,
                ].join('\n\n')),
              );
            },
          );
        },
      ),
    );
  }
}

class _DeveloperModeDetector extends StatefulWidget {
  final Widget child;
  final VoidCallback onEnterDeveloperMode;

  const _DeveloperModeDetector({
    required this.child,
    required this.onEnterDeveloperMode,
  });

  @override
  State<_DeveloperModeDetector> createState() => _DeveloperModeDetectorState();
}

class _DeveloperModeDetectorState extends State<_DeveloperModeDetector> {
  int _counter = 0;
  Timer? _timer;

  void _handleTap() {
    _counter++;
    if (_counter >= 5) {
      widget.onEnterDeveloperMode();
      _resetCounter();
    } else {
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 1), _resetCounter);
    }
  }

  void _resetCounter() {
    _counter = 0;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: _handleTap, child: widget.child);
  }
}
