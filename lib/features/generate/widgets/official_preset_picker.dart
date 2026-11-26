import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../prompt_presets.dart';

class OfficialPresetPicker extends ConsumerWidget {
  const OfficialPresetPicker({
    super.key,
    required this.model,
    this.medium = false,
  });
  final String model;
  final bool medium;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final presets = ref.watch(promptPresetsProvider).value;
    final active = ref.watch(activePromptPresetIdProvider);
    final id = remapPromptPresetId(
      active,
      presets?.presets ?? kDefaultPromptPresets,
      model,
    );
    final pair =
        OfficialPromptPair.parse(id)?.forModel(model) ??
        switch (id) {
          'none' => const OfficialPromptPair(
            QualityTier.none,
            NegativeTier.none,
          ),
          'v5-light' => const OfficialPromptPair(
            QualityTier.light,
            NegativeTier.light,
          ),
          'v5-standard' => const OfficialPromptPair(
            QualityTier.standard,
            NegativeTier.heavy,
          ),
          _ => null,
        };
    final uc = medium ? NegativeTier.heavy : pair?.negative;
    final qualityOptions = [
      QualityTier.standard,
      if (officialModelKey(model) == 'v5') QualityTier.light,
      QualityTier.none,
    ];
    final quality = pair?.quality;
    // A legacy/custom preset may have no exact official equivalent. Keep it
    // active until the user explicitly makes a selection.
    final fallbackNegative = id == 'heavy'
        ? NegativeTier.heavy
        : id == 'light'
        ? NegativeTier.light
        : NegativeTier.none;
    final fallbackQuality = id == 'light' || id == 'heavy'
        ? QualityTier.standard
        : QualityTier.none;
    void select(QualityTier q, NegativeTier n) => ref
        .read(promptPresetsProvider.notifier)
        .setActive(OfficialPromptPair(q, n).id);
    final positive = _field<QualityTier>(
      l.officialPositivePreset,
      l.officialPositivePosition,
      quality,
      qualityOptions,
      (v) => qualityTierName(l, v),
      (v) => select(v, pair?.negative ?? fallbackNegative),
      l,
    );
    final negative = _field<NegativeTier>(
      l.officialNegativePreset,
      medium ? l.officialMediumNegativePosition : l.officialNegativePosition,
      uc,
      negativeTiersForModel(model),
      (v) => negativeTierName(l, v),
      medium ? null : (v) => select(quality ?? fallbackQuality, v),
      l,
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 390
          ? Column(children: [positive, const SizedBox(height: 12), negative])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: positive),
                const SizedBox(width: 12),
                Expanded(child: negative),
              ],
            ),
    );
  }

  Widget _field<T>(
    String label,
    String position,
    T? value,
    List<T> options,
    String Function(T) name,
    void Function(T)? select,
    AppLocalizations l,
  ) => InputDecorator(
    decoration: InputDecoration(
      labelText: label,
      helperText: position,
      helperMaxLines: 3,
      border: const OutlineInputBorder(),
      isDense: true,
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        key: ValueKey(label),
        value: value,
        isExpanded: true,
        isDense: true,
        hint: Text(
          l.combinedPresetActive,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        items: [
          for (final option in options)
            DropdownMenuItem(value: option, child: Text(name(option))),
        ],
        onChanged: select == null
            ? null
            : (value) {
                if (value != null) select(value);
              },
      ),
    ),
  );
}
