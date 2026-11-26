import '../../../l10n/l10n.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/store/app_stores.dart';
import '../../generate/widgets/common.dart' show hintSnack;
import '../gallery_output_folder.dart';
import 'gallery_toolbar_button.dart';

/// Opens the same works folder from the gallery or the creation toolbar.
class GalleryOutputFolderButton extends ConsumerStatefulWidget {
  const GalleryOutputFolderButton({super.key, this.canvasStyle});

  final ButtonStyle? canvasStyle;

  @override
  ConsumerState<GalleryOutputFolderButton> createState() =>
      _GalleryOutputFolderButtonState();
}

class _GalleryOutputFolderButtonState
    extends ConsumerState<GalleryOutputFolderButton> {
  bool get _visible => TickerMode.getValuesNotifier(context).value.enabled;

  Future<void> _open() async {
    final store = ref.read(appStoresProvider).desktopOutput;
    try {
      await ref.read(galleryOutputFolderProvider.notifier).open();
      if (mounted && _visible && store.lastMigration?.hasErrors == true) {
        hintSnack(context, l10nNow.desktopSomeOlderImagesAreStillInTheirOriginal);
      }
    } on TimeoutException {
      if (mounted && _visible) hintSnack(context, l10nNow.desktopOpeningTheImagesFolderTimedOutTryAgain);
    } catch (_) {
      if (mounted && _visible) {
        hintSnack(context, '无法打开作品文件夹，请检查目录是否可用：${store.root.path}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final opening = ref.watch(galleryOutputFolderProvider);
    final onPressed = opening ? null : _open;
    final label = opening ? '正在打开…' : '作品文件夹';
    const key = ValueKey('desktop-gallery-folder');
    return Tooltip(
      message: '作品文件夹：${ref.read(appStoresProvider).desktopOutput.root.path}',
      child: widget.canvasStyle == null
          ? GalleryToolbarButton(
              key: key,
              onPressed: onPressed,
              icon: Icons.folder_open_outlined,
              label: label,
            )
          : TextButton.icon(
              key: key,
              style: widget.canvasStyle,
              onPressed: onPressed,
              icon: const Icon(Icons.folder_open_outlined, size: 18),
              label: Text(label),
            ),
    );
  }
}
