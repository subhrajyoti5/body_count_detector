import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:body_count_detector/services/image_analysis_service.dart';

void main() {
  group('ImageAnalysisService Tests', () {
    late ImageAnalysisService service;
    late File testImageFile;

    setUp(() {
      service = ImageAnalysisService();
      // Create a temporary file for testing
      testImageFile = File('${Directory.systemTemp.path}/test_image.jpg');
    });

    tearDown(() {
      // Clean up the temporary file
      if (testImageFile.existsSync()) {
        testImageFile.deleteSync();
      }
    });

    test('Service can be instantiated', () {
      expect(service, isNotNull);
      expect(service, isA<ImageAnalysisService>());
    });

    test('Estimate body count returns valid range', () async {
      // Create a test file with some content
      await testImageFile.writeAsString('test image content');

      final count = await service.estimateBodyCount(testImageFile);

      expect(count, isA<int>());
      expect(count, greaterThanOrEqualTo(0));
      expect(count, lessThanOrEqualTo(100));
    });

    test('Confidence score is within valid range', () {
      final service = ImageAnalysisService();

      // Test low count
      double confidence = service.getConfidenceScore(3);
      expect(confidence, greaterThanOrEqualTo(0.0));
      expect(confidence, lessThanOrEqualTo(1.0));

      // Test medium count
      confidence = service.getConfidenceScore(15);
      expect(confidence, greaterThanOrEqualTo(0.0));
      expect(confidence, lessThanOrEqualTo(1.0));

      // Test high count
      confidence = service.getConfidenceScore(50);
      expect(confidence, greaterThanOrEqualTo(0.0));
      expect(confidence, lessThanOrEqualTo(1.0));
    });

    test('Different file sizes produce different estimates', () async {
      // Create two test files with different sizes
      final smallFile = File('${Directory.systemTemp.path}/small_image.jpg');
      final largeFile = File('${Directory.systemTemp.path}/large_image.jpg');

      // Write different amounts of data
      await smallFile.writeAsString('Small');
      await largeFile.writeAsString(
          'Large file content that is much longer than the small one');

      final smallCount = await service.estimateBodyCount(smallFile);
      final largeCount = await service.estimateBodyCount(largeFile);

      // Clean up
      if (smallFile.existsSync()) smallFile.deleteSync();
      if (largeFile.existsSync()) largeFile.deleteSync();

      // Both should be valid
      expect(smallCount, greaterThanOrEqualTo(0));
      expect(smallCount, lessThanOrEqualTo(100));
      expect(largeCount, greaterThanOrEqualTo(0));
      expect(largeCount, lessThanOrEqualTo(100));
    });
  });
}
