import '../../l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../gallery/albums/album_state.dart';
import '../gallery/gallery_state.dart';
import '../gallery/desktop_image_save.dart';
import 'desktop_gallery_browser.dart';
import '../gallery/widgets/gallery_grid_sheet.dart';
import '../generate/generation_controller.dart';
import '../generate/widgets/common.dart' show hintSnack;
import '../inpaint/inpaint_overlay.dart' show inpaintSessionProvider;
import '../shell/shell_state.dart';
import 'desktop_library_picker.dart';
import 'desktop_library_state.dart';

void returnToDesktopCreation(WidgetRef ref) =>
    ref.read(shellIndexProvider.notifier).select(kTabCreate);

void openDesktopGallery(WidgetRef ref, {bool currentLibrary = false}) {
  ref.read(desktopLibraryProvider.notifier).refreshDay();
  ref
      .read(desktopGalleryLocationProvider.notifier)
      .open(
        currentLibrary ? ref.read(desktopLibraryProvider).albumId : null,
        overview: !currentLibrary,
      );
  ref.read(shellIndexProvider.notifier).select(kTabGallery);
}

Future<void> showDesktopLibraryPicker(
  BuildContext context,
  WidgetRef ref,
) async {
  if (ref.read(inpaintSessionProvider) != null) {
    hintSnack(context, l10nNow.desktopFinishInpaintingToSwitchGalleries);
    return;
  }
  final choice = await showLibraryChoiceDialog(context);
  if (choice == null || !context.mounted) return;
  // 浏览别的图库不等于主动改选历史图，保留当前任务的画布跟随。
  final following = ref.read(generationProvider).selected != null;
  ref
      .read(desktopLibraryProvider.notifier)
      .choose(choice.albumId, automatic: choice.automatic);
  if (!following && ref.read(desktopAutoSaveProvider)) {
    ref
        .read(galleryProvider.notifier)
        .select(ref.read(creationFilmViewProvider).selectedId);
  }
}

class DesktopGalleryPage extends StatelessWidget {
  const DesktopGalleryPage({super.key});
  @override
  Widget build(BuildContext context) => const DesktopGalleryBrowser();
}

class DesktopLibraryButton extends ConsumerWidget {
  const DesktopLibraryButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(desktopLibraryProvider);
    final history = !ref.watch(desktopAutoSaveProvider);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: TextButton.icon(
            key: const ValueKey('desktop-library-picker'),
            style: TextButton.styleFrom(
              backgroundColor: context.scheme.primary.withValues(alpha: .08),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              minimumSize: const Size(0, 36),
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () => showDesktopLibraryPicker(context, ref),
            icon: Icon(
              selection.automatic
                  ? Icons.calendar_month_outlined
                  : Icons.photo_library_outlined,
              size: 16,
            ),
            label: Text(
              l10nNow.desktopSwitchGallery,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelMedium!.copyWith(
                color: context.scheme.primary,
              ),
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('desktop-history-browse'),
          tooltip: history ? '浏览生图历史' : '浏览当前图库',
          onPressed: () =>
              showGalleryGrid(context, desktop: true, history: history),
          icon: const Icon(Icons.expand_less, size: 18),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
