import 'dart:io';
import 'package:plana_app/features/desktop/desktop_library_state.dart';
import 'package:plana_app/core/store/storage_settings.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plana_app/core/platform/desktop.dart';
import 'package:plana_app/core/store/app_stores.dart';
import 'package:plana_app/features/gallery/albums/album_models.dart';
import 'package:plana_app/features/gallery/desktop_image_save.dart';
import 'package:plana_app/features/gallery/gallery_search.dart';
import 'package:plana_app/features/gallery/gallery_state.dart';
import 'package:plana_app/features/gallery/albums/album_state.dart';
import 'package:plana_app/features/generate/models.dart';

class _Search extends GallerySearchNotifier {
  @override
  GallerySearchState build() => const GallerySearchState();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late AppStores stores;
  late ProviderContainer container;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('plana_delete_recovery_');
    stores = await AppStores.open(rootOverride: root);
    container = ProviderContainer(
      overrides: [
        appStoresProvider.overrideWithValue(stores),
        desktopModeProvider.overrideWithValue(true),
        gallerySearchProvider.overrideWith(_Search.new),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await stores.flushForExit();
    await root.delete(recursive: true);
  });

  test(
    'canvas follows the switch; history retention leaves saved works in their chosen library',
    () async {
      final bytes = await File('assets/app_icon.png').readAsBytes();
      final settings = container.read(storageSettingsProvider.notifier);
      await container.read(storageSettingsProvider.future);
      await settings.patch((s) => s.copyWith(historyCap: 2));
      final gallery = container.read(galleryProvider.notifier);
      final toggle = container.read(desktopAutoSaveProvider.notifier);
      final library = container.read(desktopLibraryProvider.notifier);
      final albums = container.read(albumsProvider.notifier);
      final first = await albums.create('作品甲');
      final second = await albums.create('作品乙');
      Future<String> draw(int seed) async => (await gallery.addResultToGallery(
        generated: true,
        bytes: bytes,
        seed: seed,
        width: 256,
        height: 256,
        target: container.read(gallerySaveTargetProvider),
      )).id;
      List<int> seeds() => container
          .read(creationFilmViewProvider)
          .results
          .map((r) => r.seed)
          .toList();
      library.choose(first);
      await toggle.setEnabled(false);
      final oldest = await draw(1);
      library.choose(second);
      expect(seeds(), [1]);
      await gallery.saveHistoryToLibrary(oldest);
      final saved = container.read(libraryImagesProvider).single;
      expect(container.read(albumsProvider).contains(second, saved.id), isTrue);
      await draw(2);
      await toggle.setEnabled(true);
      expect(seeds(), [1]);
      library.choose(first);
      expect(seeds(), isEmpty);
      await draw(3);
      expect(seeds(), [3]);
      await draw(4);
      expect(seeds(), [4, 3]);
      final filenames = await stores.desktopOutput
          .folderFor(first, DateTime.now())
          .list()
          .where((f) => f.path.endsWith('.png'))
          .map((f) => f.uri.pathSegments.last)
          .toList();
      expect(
        filenames,
        unorderedEquals([
          for (final n in ['0001', '0002'])
            '${desktopDayKey(DateTime.now())}_$n.png',
        ]),
      );
      library.choose(second);
      expect(seeds(), [1]);
      await toggle.setEnabled(false);
      expect(seeds(), [4, 3]);
      expect(await stores.gallery.readImage(oldest), isNull);
      expect(await stores.gallery.readImage(saved.id), bytes);
      await settings.patch((s) => s.copyWith(historyCap: 1));
      await stores.gallery.pendingChanges;
      expect(seeds(), [4]);
      expect(container.read(libraryImagesProvider), hasLength(3));
      await gallery.deleteResultsVerified([saved.id]);
      expect(
        await stores.desktopOutput.folderFor(second, DateTime.now()).exists(),
        isFalse,
      );
      expect(seeds(), [4]);
    },
  );

  test(
    'generation history and saved works survive restart and can be deleted independently',
    () async {
      final bytes = await File('assets/app_icon.png').readAsBytes();
      final input = GenerateState.initial().copyWith(prompt: 'a snowy garden');
      final gallery = container.read(galleryProvider.notifier);
      expect(container.read(desktopAutoSaveProvider), isTrue);
      await container.read(desktopAutoSaveProvider.notifier).setEnabled(false);
      final unsaved = await gallery.addResultToGallery(
        generated: true,
        bytes: bytes,
        width: 256,
        height: 256,
        seed: 42,
        input: input,
        target: const GallerySaveTarget.all(),
      );
      expect(container.read(libraryImagesProvider), isEmpty);
      expect(
        container.read(generationHistoryViewProvider).selectedId,
        unsaved.id,
      );
      expect(await stores.desktopOutput.root.exists(), isFalse);
      await stores.flushForExit();
      final history = stores.gallery.historyDirectory;
      expect(
        await FileSystemEntity.identical(
          history.path,
          '${root.path}/gallery/history',
        ),
        isTrue,
      );
      final id = unsaved.id;
      final images = File('${history.path}/$id.png');
      final inputFile = File('${history.path}/inputs/$id.json');
      expect(await images.readAsBytes(), bytes);
      expect(await inputFile.exists(), isTrue);
      final oldRoot = '${root.path}/gallery';
      expect(await File('$oldRoot/images/$id.png').exists(), isFalse);
      // Recreate the previous layout and reopen. The ID, prompt, pixels and
      // thumbnail are still usable, and can be saved to a gallery normally.
      await images.rename('$oldRoot/images/$id.png');
      await inputFile.rename('$oldRoot/inputs/$id.json');
      for (final thumb in await Directory(
        '${history.path}/thumbs',
      ).list().toList()) {
        await thumb.rename('$oldRoot/thumbs/${thumb.uri.pathSegments.last}');
      }
      final reopened = await AppStores.open(rootOverride: root);
      expect(await images.readAsBytes(), bytes);
      expect(await inputFile.exists(), isTrue);
      expect(await File('$oldRoot/images/$id.png').exists(), isFalse);
      expect(await reopened.gallery.listInputIds(), contains(id));
      expect(await reopened.gallery.readThumb(id), isNotNull);
      final next = ProviderContainer(
        overrides: [
          appStoresProvider.overrideWithValue(reopened),
          desktopModeProvider.overrideWithValue(true),
          gallerySearchProvider.overrideWith(_Search.new),
        ],
      );
      addTearDown(next.dispose);
      final notifier = next.read(galleryProvider.notifier);
      expect(next.read(libraryImagesProvider), isEmpty);
      expect(next.read(generationHistoryViewProvider).results.single.seed, 42);
      expect(
        (await reopened.gallery.readInput(unsaved.id))!.prompt,
        input.prompt,
      );
      expect(await reopened.gallery.readImage(unsaved.id), bytes);
      await Future.wait([
        notifier.saveHistoryToLibrary(unsaved.id),
        notifier.saveHistoryToLibrary(unsaved.id),
      ]);
      final work = next.read(libraryImagesProvider).single;
      expect(work.savedFromHistory, unsaved.id);
      final extraAlbum = await next
          .read(albumsProvider.notifier)
          .create('另一个图库');
      await notifier.saveHistoryToLibrary(
        unsaved.id,
        target: GallerySaveTarget.album(extraAlbum),
      );
      expect(next.read(libraryImagesProvider).single.id, work.id);
      expect(next.read(albumsProvider).contains(extraAlbum, work.id), isTrue);
      expect(await File('$oldRoot/images/${work.id}.png').exists(), isFalse);
      expect(await images.exists(), isFalse);
      final public = reopened.gallery.imageFileForPreview(work.id);
      expect(await public.readAsBytes(), bytes);
      expect(
        reopened.gallery.imageFileForPreview(unsaved.id).path,
        public.path,
      );
      await reopened.flushForExit();
      final reader = await AppStores.open(rootOverride: root);
      expect(reader.gallery.imageFileForPreview(work.id).path, public.path);
      expect(await reader.gallery.readImage(unsaved.id), bytes);
      await reader.flushForExit();
      expect(await File('${history.path}/${work.id}.png').exists(), isFalse);
      expect((await reopened.gallery.readInput(work.id))!.prompt, input.prompt);
      expect(
        next.read(generationHistoryViewProvider).results.single.id,
        unsaved.id,
      );
      final files = await reopened.desktopOutput.root
          .list(recursive: true)
          .where((f) => f.path.endsWith('.png'))
          .toList();
      expect(files, hasLength(1));
      await notifier.deleteResults([unsaved.id]);
      expect(next.read(galleryProvider).libraryTrash, isEmpty);
      expect(next.read(libraryImagesProvider).single.id, work.id);
      await notifier.restoreTrash([unsaved.id]);
      expect(
        next.read(generationHistoryViewProvider).results.single.id,
        unsaved.id,
      );
      await notifier.deleteResults([unsaved.id]);
      await notifier.purgeTrash([unsaved.id]);
      expect(next.read(generationHistoryViewProvider).results, isEmpty);
      expect(await reopened.gallery.readImage(work.id), bytes);
      expect(await files.single.exists(), isTrue);
      await next.read(desktopAutoSaveProvider.notifier).setEnabled(true);
      final automatic = await notifier.addResultToGallery(
        generated: true,
        bytes: bytes,
        width: 256,
        height: 256,
        seed: 43,
        target: const GallerySaveTarget.all(),
      );
      final autoWork = next
          .read(libraryImagesProvider)
          .firstWhere((r) => r.savedFromHistory == automatic.id);
      await notifier.deleteResults([autoWork.id]);
      await notifier.purgeTrash([autoWork.id]);
      expect(
        next.read(generationHistoryViewProvider).results.single.id,
        automatic.id,
      );
      expect(await reopened.gallery.readImage(automatic.id), bytes);
      await reopened.flushForExit();
    },
  );

  test(
    'upgrading brings the previous standalone history back inside the app',
    () async {
      final bytes = await File('assets/app_icon.png').readAsBytes();
      final previous = Directory('${root.path}/生图历史');
      final image = File('${previous.path}/history_42.png');
      final input = File('${previous.path}/inputs/history_42.json');
      final thumb = File('${previous.path}/thumbs/history_42.png');
      for (final file in [image, input, thumb]) {
        await file.parent.create(recursive: true);
      }
      await image.writeAsBytes(bytes);
      await input.writeAsString('{"state":{"prompt":"garden"}}');
      await thumb.writeAsBytes(bytes);

      final loaded = await AppStores.open(rootOverride: root);
      expect(await previous.exists(), isFalse);
      expect(await loaded.gallery.readImage('history_42'), bytes);
      expect(await loaded.gallery.listInputIds(), contains('history_42'));
      expect(
        await File(
          '${loaded.gallery.historyDirectory.path}/thumbs/history_42.png',
        ).readAsBytes(),
        bytes,
      );
      expect(loaded.gallery.initialResults.single.isHistoryEntry, isTrue);
      await loaded.flushForExit();
    },
  );

  test('recovers unindexed history separately from saved works', () async {
    final bytes = await File('assets/app_icon.png').readAsBytes();
    final history = stores.gallery.historyDirectory;
    for (final id in ['history_5', 'history_12']) {
      await File('${history.path}/$id.png').writeAsBytes(bytes);
    }
    await File('${root.path}/gallery/images/gen7.png').writeAsBytes(bytes);
    await File('${history.path}/unrelated.png').writeAsBytes(bytes);
    final index = File('${root.path}/gallery/index.json');
    if (await index.exists()) await index.delete();

    final rebuilt = await AppStores.open(rootOverride: root);
    expect(rebuilt.gallery.initialResults.map((r) => r.id), [
      'history_12',
      'history_5',
      'gen7',
    ]);
    expect(rebuilt.gallery.seq, 13);
    await rebuilt.flushForExit();

    await index.writeAsString('{"seq":8,"items":[{"id":"gen7","t":1}]}');
    final loaded = await AppStores.open(rootOverride: root);
    expect(
      loaded.gallery.initialResults.map((r) => r.id),
      unorderedEquals(['history_5', 'history_12', 'gen7']),
    );
    expect(loaded.gallery.seq, 13);
    await loaded.flushForExit();
  });

  test(
    'deleted image and auxiliary recovery files stay deleted after restart',
    () async {
      final gallery = container.read(galleryProvider.notifier);
      final bytes = await File('assets/app_icon.png').readAsBytes();
      final image = await gallery.addResultToGallery(
        bytes: bytes,
        width: 256,
        height: 256,
        seed: 42,
        target: const GallerySaveTarget.all(),
      );
      final paths = [
        '${root.path}/gallery/images/${image.id}.png',
        '${root.path}/gallery/thumbs/${image.id}.png',
        '${root.path}/gallery/thumbs/${image.id}.jpg',
        '${root.path}/gallery/thumbs/${image.id}.json',
        '${root.path}/gallery/inputs/${image.id}.json',
      ];
      for (final path in paths) {
        await File(
          '$path.tmp',
        ).writeAsBytes(path.endsWith('.png') ? bytes : [123, 125]);
        await File('$path.pending').writeAsString('{}');
        await File(
          '$path.bak',
        ).writeAsBytes(path.endsWith('.png') ? bytes : [123, 125]);
      }
      expect(await gallery.deleteResultsVerified([image.id]), {image.id});
      await stores.flushForExit();
      final reopened = await AppStores.open(rootOverride: root);
      expect(reopened.gallery.initialResults, isEmpty);
      expect(await reopened.gallery.readImage(image.id), isNull);
      for (final path in paths) {
        for (final suffix in ['', '.tmp', '.pending', '.bak']) {
          expect(await File('$path$suffix').exists(), isFalse);
        }
      }
      await reopened.flushForExit();
    },
  );

  test(
    'failed recovery cleanup preserves the original and record for retry',
    () async {
      final gallery = container.read(galleryProvider.notifier);
      final image = await gallery.addResultToGallery(
        bytes: await File('assets/app_icon.png').readAsBytes(),
        width: 256,
        height: 256,
        seed: 42,
        target: const GallerySaveTarget.all(),
      );
      final original = File('${root.path}/gallery/images/${image.id}.png');
      final blocked = await Directory('${original.path}.tmp').create();
      expect(await gallery.deleteResultsVerified([image.id]), isEmpty);
      expect(
        await stores.gallery.imageFileForPreview(image.id).exists(),
        isTrue,
      );
      expect(container.read(galleryProvider).results.single.id, image.id);
      await blocked.delete();
      expect(await gallery.deleteResultsVerified([image.id]), {image.id});
    },
  );
}
