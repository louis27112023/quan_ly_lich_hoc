import 'package:intl/intl.dart';
import '../models/schedule.dart';
import 'storage_adapter.dart';

class SampleDataHelper {
  static final StorageAdapter _storage = StorageAdapter();

  // Generate sample schedules for testing
  static Future<void> generateSampleData() async {
    final now = DateTime.now();

    final sampleSchedules = [
      // Technology courses
      Schedule(
        title: 'Lập trình Mobile',
        time: '07:30',
        date: DateFormat('d/M/yyyy').format(now),
        description: 'Học Flutter và React Native - Phòng A101',
        category: SubjectCategory.technology,
      ),
      Schedule(
        title: 'Cơ sở dữ liệu',
        time: '09:30',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 1))),
        description: 'SQL và NoSQL - Phòng B202, mang laptop',
        category: SubjectCategory.technology,
      ),
      Schedule(
        title: 'Trí tuệ nhân tạo',
        time: '13:30',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 2))),
        description: 'Machine Learning cơ bản - Lab C301',
        category: SubjectCategory.technology,
      ),

      // Business courses
      Schedule(
        title: 'Quản trị kinh doanh',
        time: '08:00',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 3))),
        description: 'Chiến lược marketing - Giảng đường D1',
        category: SubjectCategory.business,
      ),
      Schedule(
        title: 'Kinh tế vi mô',
        time: '10:00',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 4))),
        description: 'Cung cầu thị trường - Phòng E102',
        category: SubjectCategory.business,
      ),

      // Medical courses
      Schedule(
        title: 'Giải phẫu học',
        time: '07:00',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 5))),
        description: 'Hệ tuần hoàn - Phòng thí nghiệm Y1',
        category: SubjectCategory.medical,
      ),
      Schedule(
        title: 'Dược lý học',
        time: '14:00',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 6))),
        description: 'Thuốc kháng sinh - Giảng đường Y2',
        category: SubjectCategory.medical,
      ),

      // Arts courses
      Schedule(
        title: 'Lịch sử nghệ thuật',
        time: '09:00',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 7))),
        description: 'Phục hưng Châu Âu - Phòng F201',
        category: SubjectCategory.arts,
      ),
      Schedule(
        title: 'Vẽ kỹ thuật',
        time: '15:00',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 8))),
        description: 'Phối cảnh 3D - Xưởng vẽ F301',
        category: SubjectCategory.arts,
      ),

      // Science courses
      Schedule(
        title: 'Vật lý đại cương',
        time: '08:30',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 9))),
        description: 'Cơ học Newton - Lab G101',
        category: SubjectCategory.science,
      ),
      Schedule(
        title: 'Hóa học hữu cơ',
        time: '13:00',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 10))),
        description: 'Phản ứng thế - Lab G202',
        category: SubjectCategory.science,
      ),

      // Language courses
      Schedule(
        title: 'Tiếng Anh giao tiếp',
        time: '07:30',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 11))),
        description: 'Speaking & Listening - Phòng H101',
        category: SubjectCategory.language,
      ),
      Schedule(
        title: 'Tiếng Nhật cơ bản',
        time: '16:00',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 12))),
        description: 'Hiragana & Katakana - Phòng H202',
        category: SubjectCategory.language,
      ),

      // Other courses
      Schedule(
        title: 'Giáo dục thể chất',
        time: '06:30',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 13))),
        description: 'Bóng rổ - Sân thể thao',
        category: SubjectCategory.other,
      ),
      Schedule(
        title: 'Giáo dục quốc phòng',
        time: '14:30',
        date: DateFormat('d/M/yyyy').format(now.add(const Duration(days: 14))),
        description: 'Chiến thuật cơ bản - Hội trường chính',
        category: SubjectCategory.other,
      ),
    ];

    // Insert all sample schedules
    for (var schedule in sampleSchedules) {
      await _storage.insertSchedule(schedule);
    }
  }

  // Clear all data
  static Future<void> clearAllData() async {
    await _storage.deleteAllSchedules();
  }
}
