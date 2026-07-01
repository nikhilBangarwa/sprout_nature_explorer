import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

import '../domain/nature_label_matcher.dart';

/// Runs on-device image labeling through Google ML Kit.
class NatureLabelService {
  NatureLabelService({NatureLabelMatcher? matcher})
      : _matcher = matcher ?? const NatureLabelMatcher();

  final NatureLabelMatcher _matcher;
  ImageLabeler? _labeler;

  Future<void> initialize() async {
    _labeler = ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: 0.45),
    );
    debugPrint('NatureHunt: ML Kit image labeler initialized.');
  }

  Future<NatureMatchResult> analyzeImage(String imagePath) async {
    final labeler = _labeler;
    if (labeler == null) {
      throw StateError('NatureLabelService must be initialized before use.');
    }

    final inputImage = InputImage.fromFilePath(imagePath);
    final labels = await labeler.processImage(inputImage);

    final simplified = labels
        .map(
          (label) => (
            text: label.label,
            confidence: label.confidence,
          ),
        )
        .toList();

    debugPrint(
      'NatureHunt: ML Kit returned ${labels.length} labels for $imagePath.',
    );
    for (final label in labels) {
      debugPrint(
        'NatureHunt: label="${label.label}" confidence=${label.confidence.toStringAsFixed(2)}',
      );
    }

    return _matcher.matchLabels(simplified);
  }

  Future<void> dispose() async {
    await _labeler?.close();
    _labeler = null;
    debugPrint('NatureHunt: ML Kit image labeler disposed.');
  }
}
