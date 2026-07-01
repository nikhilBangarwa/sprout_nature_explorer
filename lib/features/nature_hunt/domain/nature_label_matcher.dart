/// Categories the Nature Hunt can recognize from ML Kit labels.
enum NatureCategory {
  flower,
  plant,
  tree,
  leaf,
}

/// Result of matching ML Kit labels against nature keywords.
class NatureMatchResult {
  const NatureMatchResult({
    required this.detectedCategories,
    required this.topLabel,
    required this.confidence,
    required this.foundFlower,
  });

  final Set<NatureCategory> detectedCategories;
  final String topLabel;
  final double confidence;
  final bool foundFlower;

  bool get foundPlant => detectedCategories.contains(NatureCategory.plant);
  bool get foundTree => detectedCategories.contains(NatureCategory.tree);
  bool get foundLeaf => detectedCategories.contains(NatureCategory.leaf);
}

/// Maps google_mlkit_image_labeling results to preschool nature categories.
class NatureLabelMatcher {
  const NatureLabelMatcher();

  static const Map<NatureCategory, List<String>> _keywords = <NatureCategory, List<String>>{
    NatureCategory.flower: <String>[
      'flower',
      'blossom',
      'rose',
      'daisy',
      'tulip',
      'petal',
      'wildflower',
      'lily',
      'sunflower',
      'floral',
      'bouquet',
    ],
    NatureCategory.plant: <String>[
      'plant',
      'houseplant',
      'vegetation',
      'shrub',
      'herb',
      'garden',
      'greenery',
    ],
    NatureCategory.tree: <String>[
      'tree',
      'wood',
      'trunk',
      'branch',
      'forest',
      'oak',
      'pine',
    ],
    NatureCategory.leaf: <String>[
      'leaf',
      'foliage',
      'leaves',
      'fern',
    ],
  };

  NatureMatchResult matchLabels(List<({String text, double confidence})> labels) {
    final detected = <NatureCategory>{};
    var topLabel = 'No nature object found';
    var topConfidence = 0.0;

    for (final label in labels) {
      final normalized = label.text.toLowerCase();

      if (label.confidence > topConfidence) {
        topConfidence = label.confidence;
        topLabel = label.text;
      }

      for (final entry in _keywords.entries) {
        final matches = entry.value.any(normalized.contains);
        if (matches) {
          detected.add(entry.key);
        }
      }
    }

    return NatureMatchResult(
      detectedCategories: detected,
      topLabel: topLabel,
      confidence: topConfidence,
      foundFlower: detected.contains(NatureCategory.flower),
    );
  }

  String displayName(NatureCategory category) {
    return switch (category) {
      NatureCategory.flower => 'Flower',
      NatureCategory.plant => 'Plant',
      NatureCategory.tree => 'Tree',
      NatureCategory.leaf => 'Leaf',
    };
  }

  /// Preschool-friendly result text shown in the UI (never raw ML Kit labels).
  String foundMessage(NatureCategory category) {
    return switch (category) {
      NatureCategory.flower => 'Flower Found',
      NatureCategory.plant => 'Plant Found',
      NatureCategory.tree => 'Tree Found',
      NatureCategory.leaf => 'Leaf Found',
    };
  }

  /// Only challenge-related categories that were detected, in display order.
  List<String> foundMessages(NatureMatchResult result) {
    const order = NatureCategory.values;
    return order
        .where(result.detectedCategories.contains)
        .map(foundMessage)
        .toList();
  }
}
