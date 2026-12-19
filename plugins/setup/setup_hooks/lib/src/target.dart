import 'package:code_assets/code_assets.dart';

import 'error.dart';

class Target {
  const Target(this.os, this.architecture);

  final OS os;
  final Architecture architecture;

  String get triple => rustTriple(os, architecture);

  /// CMake's `FLUTTER_TARGET_PLATFORM`; a macOS app holds one slice, so one key serves either.
  String get key =>
      os == OS.macOS ? os.name : '${os.name}-${architecture.name}';

  bool get hasHelper => os == OS.linux || os == OS.windows;

  String get executableExtension => os == OS.windows ? '.exe' : '';

  @override
  String toString() => '$os/$architecture';
}

String rustTargetTriple(CodeConfig code) =>
    rustTriple(code.targetOS, code.targetArchitecture);

String rustTriple(OS os, Architecture architecture) {
  if (os == OS.android && architecture != Architecture.arm64) {
    throw BuildException('Android requires arm64');
  }
  final arch = switch (architecture) {
    Architecture.arm64 => 'aarch64',
    Architecture.x64 => 'x86_64',
    final other => throw BuildException('No Rust target for $os $other'),
  };
  return switch (os) {
    OS.android => '$arch-linux-android',
    OS.macOS => '$arch-apple-darwin',
    OS.linux => '$arch-unknown-linux-gnu',
    OS.windows => '$arch-pc-windows-msvc',
    final other => throw BuildException('No Rust target for $other'),
  };
}
