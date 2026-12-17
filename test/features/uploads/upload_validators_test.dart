import 'package:flutter_test/flutter_test.dart';
import 'package:pushare/features/uploads/bloc/upload_validators.dart';
import 'package:pushare/features/uploads/data/upload_file_picker.dart';

void main() {
  group('UploadValidators', () {
    test('validates title length boundaries', () {
      expect(UploadValidators.title(''), isNotNull);
      expect(UploadValidators.title('abc'), isNotNull);
      expect(UploadValidators.title('SE202 Midterm Notes'), isNull);
    });

    test('validates major and academic year against catalog', () {
      expect(UploadValidators.major(null), isNotNull);
      expect(UploadValidators.major('Unknown Major'), isNotNull);
      expect(UploadValidators.major('Software Engineering'), isNull);

      expect(UploadValidators.academicYear(''), isNotNull);
      expect(UploadValidators.academicYear('5th Year'), isNotNull);
      expect(UploadValidators.academicYear('2nd Year'), isNull);
    });

    test('validates course name or code', () {
      expect(UploadValidators.course(' '), isNotNull);
      expect(UploadValidators.course('A'), isNotNull);
      expect(UploadValidators.course('Mobile Programming'), isNull);
    });

    test('validates file presence, size limit, and allowed extension', () {
      expect(UploadValidators.file(null), isNotNull);
      expect(
        UploadValidators.file(
          const PickedUploadFile(name: 'empty.pdf', sizeBytes: 0),
        ),
        isNotNull,
      );
      expect(
        UploadValidators.file(
          const PickedUploadFile(
            name: 'huge.pdf',
            sizeBytes: UploadValidators.maxFileSizeBytes + 1,
          ),
        ),
        isNotNull,
      );
      expect(
        UploadValidators.file(
          const PickedUploadFile(name: 'script.exe', sizeBytes: 1024),
        ),
        isNotNull,
      );
      expect(
        UploadValidators.file(
          const PickedUploadFile(name: 'notes.pdf', sizeBytes: 4096),
        ),
        isNull,
      );
    });
  });
}
