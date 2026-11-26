import '../../l10n/l10n.dart';

enum QualityTier { standard, light, none }

enum NegativeTier { heavy, light, furryFocus, humanFocus, none }

/// A canvas already persists a preset ID in its history, workspace and queues.
/// Keep the two official choices together in that slot so old snapshots still load.
class OfficialPromptPair {
  const OfficialPromptPair(this.quality, this.negative);

  final QualityTier quality;
  final NegativeTier negative;
  String get id => 'official/${quality.name}/${negative.name}';

  static OfficialPromptPair? parse(String id) {
    final parts = id.split('/');
    if (parts.length != 3 || parts.first != 'official') return null;
    final q = QualityTier.values.asNameMap()[parts[1]];
    final n = NegativeTier.values.asNameMap()[parts[2]];
    return q == null || n == null ? null : OfficialPromptPair(q, n);
  }

  static OfficialPromptPair? fromAaalice(Object? settings) {
    if (settings is! Map) return null;
    final q = QualityTier.values.asNameMap()[settings['qualityPreset']];
    final n = switch (settings['ucPreset']) {
      0 || 4 => NegativeTier.heavy,
      1 || 5 => NegativeTier.light,
      2 || 6 => NegativeTier.humanFocus,
      3 => NegativeTier.none,
      7 => NegativeTier.furryFocus,
      _ => null,
    };
    return q == null || n == null ? null : OfficialPromptPair(q, n);
  }

  OfficialPromptPair forModel(String model) {
    final key = officialModelKey(model);
    return OfficialPromptPair(
      quality == QualityTier.light && key != 'v5'
          ? QualityTier.standard
          : quality,
      negativeTiersForModel(model).contains(negative)
          ? negative
          : NegativeTier.none,
    );
  }

  String positiveText(String model) => switch (quality) {
    QualityTier.none => '',
    QualityTier.light when officialModelKey(model) == 'v5' =>
      'very aesthetic, amazing quality, no text',
    _ => _standardQuality[officialModelKey(model)] ?? '',
  };

  String negativeText(String model) =>
      _negativeText[officialModelKey(model)]?[negative] ?? '';
}

String officialModelKey(String model) {
  final m = model.toLowerCase();
  final curated = m.contains('curated');
  if (m.contains('4.5') || m.contains('4-5')) {
    return curated ? 'v4.5-curated' : 'v4.5-full';
  }
  if (m.startsWith('v4') ||
      m.startsWith('nai 4') ||
      m.startsWith('nai-diffusion-4')) {
    return curated ? 'v4-curated' : 'v4-full';
  }
  if (m.startsWith('v3') ||
      m.startsWith('nai 3') ||
      m.startsWith('nai-diffusion-3')) {
    return 'v3';
  }
  return 'v5';
}

// Order is the API's ucPreset index for the active model.
List<NegativeTier> negativeTiersForModel(String model) =>
    switch (officialModelKey(model)) {
      'v4.5-curated' || 'v3' => const [
        NegativeTier.heavy,
        NegativeTier.light,
        NegativeTier.humanFocus,
        NegativeTier.none,
      ],
      'v4-full' || 'v4-curated' => const [
        NegativeTier.heavy,
        NegativeTier.light,
        NegativeTier.none,
      ],
      _ => NegativeTier.values,
    };

String qualityTierName(AppLocalizations l, QualityTier tier) => switch (tier) {
  QualityTier.standard => l.presetStandard,
  QualityTier.light => l.presetLight,
  QualityTier.none => l.presetNone,
};
String negativeTierName(AppLocalizations l, NegativeTier tier) =>
    switch (tier) {
      NegativeTier.heavy => l.presetHeavy,
      NegativeTier.light => l.presetLight,
      NegativeTier.none => l.presetNone,
      NegativeTier.humanFocus => l.presetHumanFocus,
      NegativeTier.furryFocus => l.presetFurryFocus,
    };

const _standardQuality = {
  'v5': 'very aesthetic, masterpiece, no text',
  'v4.5-full': 'location, very aesthetic, masterpiece, no text',
  'v4.5-curated':
      'location, masterpiece, no text, -0.8::feet::, rating:general',
  'v4-full': 'no text, best quality, very aesthetic, absurdres',
  'v4-curated': 'rating:general, amazing quality, very aesthetic, absurdres',
};

const _fullNegative = {
  NegativeTier.heavy:
      'lowres, artistic error, film grain, scan artifacts, worst quality, bad quality, jpeg artifacts, very displeasing, chromatic aberration, dithering, halftone, screentone, multiple views, logo, too many watermarks, negative space, blank page',
  NegativeTier.humanFocus:
      'lowres, artistic error, film grain, scan artifacts, worst quality, bad quality, jpeg artifacts, very displeasing, chromatic aberration, dithering, halftone, screentone, multiple views, logo, too many watermarks, negative space, blank page, @_@, mismatched pupils, glowing eyes, bad anatomy',
  NegativeTier.furryFocus:
      '{worst quality}, distracting watermark, unfinished, bad quality, {widescreen}, upscale, {sequence}, {{grandfathered content}}, blurred foreground, chromatic aberration, sketch, everyone, [sketch background], simple, [flat colors], ych (character), outline, multiple scenes, [[horror (theme)]], comic',
};

const _negativeText = {
  'v5': {
    ..._fullNegative,
    NegativeTier.light:
        'lowres, bad hands, bad anatomy, artistic error, sepia, white haze, worst quality, very displeasing, jpeg artifacts, 0::ai-generated::',
  },
  'v4.5-full': {
    ..._fullNegative,
    NegativeTier.light:
        'lowres, artistic error, scan artifacts, worst quality, bad quality, jpeg artifacts, multiple views, very displeasing, too many watermarks, negative space, blank page',
  },
  'v4.5-curated': {
    NegativeTier.heavy:
        'blurry, lowres, upscaled, artistic error, film grain, scan artifacts, worst quality, bad quality, jpeg artifacts, very displeasing, chromatic aberration, halftone, multiple views, logo, too many watermarks, negative space, blank page',
    NegativeTier.light:
        'blurry, lowres, upscaled, artistic error, scan artifacts, jpeg artifacts, logo, too many watermarks, negative space, blank page',
    NegativeTier.humanFocus:
        'blurry, lowres, upscaled, artistic error, film grain, scan artifacts, bad anatomy, bad hands, worst quality, bad quality, jpeg artifacts, very displeasing, chromatic aberration, halftone, multiple views, logo, too many watermarks, @_@, mismatched pupils, glowing eyes, negative space, blank page',
  },
  'v4-full': {
    NegativeTier.heavy:
        'blurry, lowres, error, film grain, scan artifacts, worst quality, bad quality, jpeg artifacts, very displeasing, chromatic aberration, multiple views, logo, too many watermarks',
    NegativeTier.light:
        'blurry, lowres, error, worst quality, bad quality, jpeg artifacts, very displeasing',
  },
  'v4-curated': {
    NegativeTier.heavy:
        'blurry, lowres, error, film grain, scan artifacts, worst quality, bad quality, jpeg artifacts, very displeasing, chromatic aberration, logo, dated, signature, multiple views, gigantic breasts',
    NegativeTier.light:
        'blurry, lowres, error, worst quality, bad quality, jpeg artifacts, very displeasing, logo, dated, signature',
  },
};
