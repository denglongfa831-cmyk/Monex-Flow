import 'dart:io';

import 'package:fl_clash/common/release_asset.dart';

import 'context.dart';
import 'steps.dart';

const apkOutputPath = 'build/app/outputs/flutter-apk';

const flutterApkName = 'app-release.apk';

TargetPlan planApk(PackageContext context, List<ReleaseArch> arches) {
  if (arches.length != 1 || arches.single != ReleaseArch.arm64) {
    throw PackageError('Android requires exactly one arm64 artifact');
  }
  final artifacts = [
    for (final arch in arches)
      PlannedArtifact(name: context.assetName(arch, 'apk'), arch: arch),
  ];
  return TargetPlan(
    steps: [
      Task('copy $flutterApkName from $apkOutputPath '
          'into ${context.outputDirectory}', () async {
        File(context.path('$apkOutputPath/$flutterApkName'))
            .copySync(context.outputPath(artifacts.single.name));
      }),
    ],
    artifacts: artifacts,
  );
}
