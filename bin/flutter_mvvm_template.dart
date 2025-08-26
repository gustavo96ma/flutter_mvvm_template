import 'dart:io';
import 'dart:convert';

/// Simple CLI to scaffold a new Flutter project using an MVVM folder layout
/// and adding `provider` + `result_command` to `pubspec.yaml`.
///
/// Usage:
///   dart run bin/flutter_mvvm_template.dart `project_name` [target_path]
/// Example:
///   dart run bin/flutter_mvvm_template.dart my_app ./apps

Future<void> main(List<String> arguments) async {
  if (arguments.isEmpty) {
    print('Usage: flutter_mvvm_template <project_name> [target_path]');
    exit(1);
  }

  final projectName = arguments[0];
  final targetRoot = arguments.length > 1
      ? arguments[1]
      : Directory.current.path;
  final projectDir = Directory('$targetRoot/$projectName');

  if (projectDir.existsSync()) {
    stderr.writeln(
      'Error: target directory "${projectDir.path}" already exists.',
    );
    exit(2);
  }

  print('Creating Flutter project "$projectName" at ${projectDir.path}');
  // Verify `flutter` is available
  var flutterAvailable = true;
  try {
    final ver = await Process.run('flutter', ['--version']);
    if (ver.exitCode != 0) flutterAvailable = false;
  } catch (e) {
    flutterAvailable = false;
  }

  if (!flutterAvailable) {
    stderr.writeln('Erro: o comando "flutter" não foi encontrado no PATH.');
    stderr.writeln(
      'Instale o Flutter e certifique-se de que o comando `flutter` funciona no seu terminal.',
    );
    stderr.writeln(
      'Guia de instalação: https://docs.flutter.dev/get-started/install',
    );
    exit(3);
  }

  // Run `flutter create`
  try {
    final create = await Process.start('flutter', ['create', projectDir.path]);
    await stdout.addStream(create.stdout);
    await stderr.addStream(create.stderr);
    final createExit = await create.exitCode;
    if (createExit != 0) {
      stderr.writeln('flutter create failed with exit code $createExit');
      exit(createExit);
    }
  } on ProcessException catch (e) {
    stderr.writeln('Falha ao executar `flutter create`: ${e.message}');
    stderr.writeln('Verifique se o Flutter está instalado e no PATH.');
    exit(4);
  }

  // Add dependencies via `flutter pub add` so versions are resolved by pub
  final packagesToAdd = ['provider', 'result_command'];
  for (final pkg in packagesToAdd) {
    print('Adding package $pkg via flutter pub add');
    final add = await Process.start('flutter', [
      'pub',
      'add',
      pkg,
    ], workingDirectory: projectDir.path);
    await stdout.addStream(add.stdout);
    await stderr.addStream(add.stderr);
    final addExit = await add.exitCode;
    if (addExit != 0) {
      stderr.writeln('flutter pub add $pkg failed with exit code $addExit');
    }
  }

  // Create folders based on a JSON template file (single file) or fall back
  // to default MVVM lib/ structure. The JSON file should be at
  // <generator-root>/templates/structure.json and contain either an array of
  // paths or an object with a `folders` array. Paths are relative to the
  // generated project root (for example: "lib/viewmodels").
  final templateStructureFile = File(
    '${Directory.current.path}/templates/structure.json',
  );
  List<String> pathsToCreate = [];

  if (await templateStructureFile.exists()) {
    try {
      final text = await templateStructureFile.readAsString();
      final decoded = jsonDecode(text);
      if (decoded is List) {
        pathsToCreate = decoded.cast<String>();
      } else if (decoded is Map && decoded['folders'] is List) {
        pathsToCreate = (decoded['folders'] as List).cast<String>();
      } else {
        stderr.writeln(
          'templates/structure.json has unsupported shape. Expect an array of paths or {"folders": [...]}',
        );
      }
    } catch (e) {
      stderr.writeln('Failed to parse templates/structure.json: $e');
    }
  }

  if (pathsToCreate.isEmpty) {
    // fallback to default lib MVVM folders
    pathsToCreate = [
      'lib/viewmodels',
      'lib/views',
      'lib/models',
      'lib/services',
      'lib/widgets',
    ];
  }

  for (final relPath in pathsToCreate) {
    final dir = Directory('${projectDir.path}/$relPath');
    await dir.create(recursive: true);
    final gitkeep = File('${dir.path}/.gitkeep');
    if (!await gitkeep.exists()) {
      await gitkeep.writeAsString('');
    }
    print('Created ${dir.path}/.gitkeep');
  }

  // Run `flutter pub get` to fetch dependencies
  final get = await Process.start('flutter', [
    'pub',
    'get',
  ], workingDirectory: projectDir.path);
  await stdout.addStream(get.stdout);
  await stderr.addStream(get.stderr);
  final getExit = await get.exitCode;
  if (getExit != 0) {
    stderr.writeln('flutter pub get failed with exit code $getExit');
    // not exiting, project was created — user can run pub get manually
  }

  print('\nDone. Scaffold created at: ${projectDir.path}');
  print('Open the project and run: flutter run');
}
