# 🎓 Cổng Thông Tin Sinh Viên

> Ứng dụng quản lý lịch học đa nền tảng dành cho sinh viên đại học, xây dựng bằng Flutter.

---

## 📋 Mục lục

- [Tổng quan](#-tổng-quan)
- [Tính năng](#-tính-năng)
- [Công nghệ sử dụng](#-công-nghệ-sử-dụng)
- [Yêu cầu hệ thống](#-yêu-cầu-hệ-thống)
- [Cài đặt & Chạy dự án](#-cài-đặt--chạy-dự-án)
- [Cấu trúc thư mục](#-cấu-trúc-thư-mục)
- [Hướng dẫn sử dụng](#-hướng-dẫn-sử-dụng)
- [Phân quyền](#-phân-quyền)
- [Kiến trúc hệ thống](#-kiến-trúc-hệ-thống)

---

## 🌟 Tổng quan

**Cổng Thông Tin Sinh Viên** là ứng dụng quản lý lịch học toàn diện, hỗ trợ sinh viên theo dõi lịch học, quản lý điểm GPA, ôn thi hiệu quả với Pomodoro Timer và đếm ngược kỳ thi. Ứng dụng chạy trên **Android, iOS, Web, Windows, macOS và Linux**.

### Điểm nổi bật
- 🔐 Xác thực bằng **Google Sign-In** hoặc **Email/Password** qua Firebase
- 📱 Giao diện **Material Design 3** chuyên nghiệp, phong cách đại học
- 🌙 Hỗ trợ **Dark Mode** / Light Mode
- 🔔 **Thông báo nhắc lịch** tự động trước giờ học
- 👨‍💼 Phân quyền **Admin / Sinh viên** với hệ thống phân ngành đa chuyên ngành

---

## 📸 Giao diện ứng dụng

| Đăng nhập | Trang chủ | Pomodoro | Bảng điểm |
|:---:|:---:|:---:|:---:|
| ![Đăng nhập](screenshots/login_screen.png) | ![Trang chủ](screenshots/home_screen.png) | ![Pomodoro](screenshots/pomodoro_screen.png) | ![Bảng điểm](screenshots/grade_screen.png) |
| Cổng đăng nhập<br>Google / Email | Danh sách lịch học<br>Tìm kiếm & Lọc | Đồng hồ Pomodoro<br>25/5/15 phút | GPA & Điểm số<br>Thống kê tự động |

---

## ✨ Tính năng

### 1. Quản lý Lịch học (Trang chủ)
- Xem danh sách lịch học đã được phân loại theo ngành
- Tìm kiếm, lọc theo danh mục (Công nghệ, Kinh tế, Y khoa, Ngôn ngữ, Nghệ thuật, Khoa học)
- Thêm / Sửa / Xóa lịch học (Admin)
- Xem chi tiết lịch với ghi chú và bài tập
- **Hiệu ứng:** Thẻ lịch có scale-on-press animation

### 2. Thời khóa biểu tuần
- Bảng thời khóa biểu theo ngày trong tuần (Thứ 2 → Chủ nhật)
- Giao diện bảng lưới trực quan
- Nhanh chóng xem lịch học hàng tuần

### 3. Lịch tháng (Calendar)
- Lịch dạng tháng với đánh dấu ngày có lịch học
- Sử dụng widget `table_calendar`
- Chọn ngày để xem chi tiết lịch

### 4. Pomodoro Timer ⏱️
- Đồng hồ Pomodoro 25/5 phút (tùy chỉnh được)
- Theo dõi số phiên học trong ngày
- Thống kê thời gian học tập
- Hỗ trợ 3 chế độ: **Tập trung** / **Nghỉ ngắn** / **Nghỉ dài**

### 5. Bảng điểm & GPA
- Thêm điểm cho từng môn học
- Tính GPA tự động theo thang điểm 4.0
- Biểu đồ thống kê phân loại điểm
- Sử dụng thư viện `fl_chart` cho biểu đồ

### 6. Đếm ngược kỳ thi
- Thêm lịch thi với ngày và giờ
- Đếm ngược realtime (ngày, giờ, phút, giây)
- Phân loại: sắp thi / đã thi
- Thanh tiến trình visual

### 7. Thống kê
- Biểu đồ tròn phân bố môn học theo danh mục
- Biểu đồ cột thống kê lịch theo ngày
- Tổng hợp số liệu

### 8. Quản lý Sinh viên (Admin)
- Xem danh sách tất cả sinh viên đã đăng ký
- Gán **nhiều ngành** cho mỗi sinh viên (đa chuyên ngành)
- Sinh viên chỉ thấy lịch học thuộc ngành được gán

### 9. Cài đặt
- Chỉnh kích thước chữ
- Bật/tắt Dark Mode
- Bật/tắt thông báo nhắc lịch
- Tùy chỉnh thời gian nhắc trước (phút)

---

## 🛠 Công nghệ sử dụng

| Công nghệ | Phiên bản | Mục đích |
|---|---|---|
| **Flutter** | SDK ≥ 3.10.3 | Framework phát triển đa nền tảng |
| **Dart** | ≥ 3.10.3 | Ngôn ngữ lập trình |
| **Firebase Auth** | 5.5.1 | Xác thực người dùng |
| **Firebase Core** | 3.8.1 | Kết nối Firebase |
| **Google Sign-In** | 6.2.2 | Đăng nhập bằng Google |
| **SQLite (sqflite)** | 2.3.0 | Cơ sở dữ liệu local (Mobile/Desktop) |
| **sqflite_common_ffi_web** | 0.4.0 | SQLite cho Web |
| **SharedPreferences** | 2.2.0 | Lưu trữ cài đặt |
| **Provider** | 6.1.0 | State management |
| **Google Fonts** | 6.1.0 | Typography (Inter) |
| **fl_chart** | 0.68.0 | Biểu đồ thống kê |
| **table_calendar** | 3.0.9 | Widget lịch tháng |
| **flutter_local_notifications** | 17.0.0 | Thông báo nhắc lịch |
| **intl** | 0.19.0 | Định dạng ngày/giờ |
| **animations** | 2.0.11 | Hiệu ứng chuyển trang |

---

## 💻 Yêu cầu hệ thống

- **Flutter SDK** ≥ 3.10.3
- **Dart SDK** ≥ 3.10.3
- **Android Studio** hoặc **VS Code** (khuyến nghị)
- **Chrome** (để chạy Web)
- **Firebase Project** đã cấu hình (xem bên dưới)

---

## 🚀 Cài đặt & Chạy dự án

### 1. Clone dự án

```bash
git clone <repository-url>
cd quan_ly_lich_hoc
```

### 2. Cài đặt dependencies

```bash
flutter pub get
```

### 3. Cấu hình Firebase

Dự án đã có sẵn file `firebase_options.dart`. Nếu cần cấu hình lại:

```bash
# Cài Firebase CLI
npm install -g firebase-tools

# Cài FlutterFire CLI
dart pub global activate flutterfire_cli

# Cấu hình
flutterfire configure
```

### 4. Chạy ứng dụng

```bash
# Chạy trên Chrome (Web)
flutter run -d chrome

# Chạy trên Android
flutter run -d android

# Chạy trên Windows
flutter run -d windows

# Chạy trên iOS (cần macOS)
flutter run -d ios
```

### 5. Build production

```bash
# Build Web
flutter build web

# Build APK
flutter build apk --release

# Build Windows
flutter build windows
```

---

## 📁 Cấu trúc thư mục

```
quan_ly_lich_hoc/
├── lib/
│   ├── main.dart                           # Entry point, MaterialApp
│   ├── firebase_options.dart               # Firebase config tự sinh
│   │
│   ├── database/                           # 🗄 Tầng Cơ sở dữ liệu
│   │   ├── db_helper.dart                  #   SQLite helper, schema v7
│   │   ├── database_init.dart              #   Khởi tạo DB (routing)
│   │   ├── database_init_native.dart       #   Init cho Mobile/Desktop
│   │   ├── database_init_web.dart          #   Init cho Web (FFI)
│   │   └── database_init_stub.dart         #   Stub fallback
│   │
│   ├── models/                             # 📦 Data Models
│   │   ├── schedule.dart                   #   Lịch học + SubjectCategory
│   │   ├── grade.dart                      #   Điểm số
│   │   ├── exam.dart                       #   Kỳ thi
│   │   └── study_session.dart              #   Phiên Pomodoro
│   │
│   ├── screens/                            # 🖥 Màn hình UI (13 files)
│   │   ├── login_screen.dart               #   Đăng nhập Google/Email
│   │   ├── main_navigation.dart            #   Bottom Navigation + Tab
│   │   ├── home_screen.dart                #   Trang chủ lịch học
│   │   ├── timetable_screen.dart           #   Thời khóa biểu tuần
│   │   ├── calendar_screen.dart            #   Lịch tháng
│   │   ├── pomodoro_screen.dart            #   Pomodoro Timer
│   │   ├── grade_screen.dart               #   Bảng điểm & GPA
│   │   ├── exam_countdown_screen.dart      #   Đếm ngược thi
│   │   ├── statistics_screen.dart          #   Thống kê biểu đồ
│   │   ├── settings_screen.dart            #   Cài đặt ứng dụng
│   │   ├── add_edit_schedule_screen.dart   #   Thêm/Sửa lịch học
│   │   ├── schedule_detail_screen.dart     #   Chi tiết lịch học
│   │   └── user_management_screen.dart     #   Admin: Quản lý SV
│   │
│   ├── utils/                              # ⚙️ Tiện ích (13 files)
│   │   ├── app_theme.dart                  #   Theme Navy/Gold
│   │   ├── auth_service.dart               #   Firebase Authentication
│   │   ├── role_service.dart               #   Phân quyền Admin/SV
│   │   ├── storage_adapter.dart            #   Adapter đa nền tảng
│   │   ├── sample_data_helper.dart         #   Tạo dữ liệu mẫu
│   │   ├── theme_provider.dart             #   Dark/Light mode
│   │   ├── notification_service.dart       #   Dịch vụ thông báo
│   │   ├── notification_preferences_helper.dart
│   │   ├── preferences_helper.dart         #   SharedPreferences
│   │   ├── web_storage_helper.dart         #   Lưu trữ Web
│   │   ├── web_settings_storage.dart       #   Cài đặt Web
│   │   ├── web_settings_storage_web.dart   
│   │   └── web_settings_storage_stub.dart  
│   │
│   └── widgets/                            # 🧩 Widget tái sử dụng (4)
│       ├── schedule_card.dart              #   Thẻ lịch học (animated)
│       ├── category_chip.dart              #   Chip phân loại
│       ├── gradient_button.dart            #   Nút bấm chính
│       └── upcoming_schedule_banner.dart   #   Banner lịch sắp tới
│
├── android/                                # Cấu hình Android
├── ios/                                    # Cấu hình iOS
├── web/                                    # Cấu hình Web
├── windows/                                # Cấu hình Windows
├── pubspec.yaml                            # Dependencies
├── firebase.json                           # Firebase hosting
└── analysis_options.yaml                   # Quy tắc lint
```

---

## 📖 Hướng dẫn sử dụng

### Đăng nhập
1. Mở ứng dụng → Màn hình **"Cổng Thông Tin Sinh Viên"**
2. Chọn **Đăng nhập với Google** hoặc nhập **Email/Mật khẩu**
3. Bạn cũng có thể bấm **"Bỏ qua"** để dùng ở chế độ offline

### Xem lịch học (Sinh viên)
1. Sau khi đăng nhập, bạn sẽ thấy trang chủ **"Lịch Học"**
2. Nếu bạn **chưa được Admin gán ngành** → Trang lịch sẽ trống
3. Sau khi Admin gán ngành → Bạn sẽ thấy các môn thuộc ngành mình
4. Sử dụng **thanh tìm kiếm** để lọc nhanh
5. Bấm vào **chip phân loại** để lọc theo danh mục

### Quản lý lịch (Admin)
1. Đăng nhập bằng tài khoản Admin
2. Bấm nút **+** để thêm lịch học mới
3. Điền thông tin: tên môn, giờ, ngày, phòng học
4. Cuộn xuống mục **"Dành cho ngành"** → tick các ngành mục tiêu
5. Bấm **"Lưu"**

### Gán ngành cho sinh viên (Admin)
1. Vào tab **Tiện ích** → **Quản lý Sinh Viên**
2. Bấm icon ✏️ cạnh tên sinh viên
3. Tick chọn các ngành phù hợp
4. Bấm **"Lưu"**

### Sử dụng Pomodoro
1. Vào tab **Pomodoro**
2. Bấm **"Bắt đầu"** để đếm ngược 25 phút tập trung
3. Khi hết giờ → tự động chuyển sang nghỉ 5 phút
4. Theo dõi số phiên đã hoàn thành trong ngày

### Quản lý điểm
1. Vào tab **Điểm**
2. Bấm **+** để thêm điểm mới
3. Nhập tên môn, số tín chỉ, và điểm số
4. GPA sẽ được **tính tự động**

### Đếm ngược thi
1. Vào **Tiện ích** → **Đếm ngược thi**
2. Bấm **+** để thêm kỳ thi
3. Nhập tên, ngày thi, giờ thi
4. Xem đếm ngược realtime

---

## 🔐 Phân quyền

| Quyền | Admin | Sinh viên |
|---|:---:|:---:|
| Xem lịch học theo ngành | ✅ Tất cả | ✅ Chỉ ngành được gán |
| Thêm / Sửa / Xóa lịch | ✅ | ❌ |
| Gán ngành cho sinh viên | ✅ | ❌ |
| Gán ngành mục tiêu cho lịch | ✅ | ❌ |
| Xem Pomodoro, Điểm, Đếm ngược | ✅ | ✅ |
| Cài đặt giao diện | ✅ | ✅ |

> **Lưu ý:** Admin được xác định bởi email được cấu hình trong `role_service.dart`.

---

## 🏗 Kiến trúc hệ thống

```
┌─────────────────────────────────────────────────┐
│                    UI Layer                      │
│  (Screens, Widgets, Animations)                  │
├─────────────────────────────────────────────────┤
│                 State Management                 │
│  (Provider - ThemeProvider)                      │
├─────────────────────────────────────────────────┤
│               Business Logic                     │
│  (RoleService, StorageAdapter)                   │
│  ┌─────────────────┐  ┌──────────────────────┐  │
│  │ Major Filtering  │  │ Category Auto-Map    │  │
│  │ (Whitelist)      │  │ (Category → Major)   │  │
│  └─────────────────┘  └──────────────────────┘  │
├─────────────────────────────────────────────────┤
│                 Data Layer                       │
│  ┌──────────────┐     ┌───────────────────────┐ │
│  │  SQLite       │     │  SharedPreferences    │ │
│  │  (Mobile/Win) │     │  (Web Settings)       │ │
│  └──────────────┘     └───────────────────────┘ │
├─────────────────────────────────────────────────┤
│              Authentication                      │
│  (Firebase Auth + Google Sign-In)                │
└─────────────────────────────────────────────────┘
```

### Design Patterns sử dụng
- **Adapter Pattern**: `StorageAdapter` — Abstraction layer giữa UI và Data (SQLite / Web Storage)
- **Singleton Pattern**: `RoleService`, `AuthService` — Quản lý trạng thái toàn cục
- **Provider Pattern**: `ThemeProvider` — State management cho Dark/Light mode
- **Repository Pattern**: `DatabaseHelper` — CRUD operations cho SQLite

---

## 📊 Database Schema (SQLite v7)

### Bảng `schedules`
| Cột | Kiểu | Mô tả |
|---|---|---|
| id | INTEGER (PK) | ID tự tăng |
| title | TEXT | Tên môn học |
| time | TEXT | Giờ học (HH:mm) |
| date | TEXT | Ngày (d/M/yyyy) |
| description | TEXT | Mô tả, phòng học |
| category | TEXT | Phân loại môn |
| userId | TEXT | UID người tạo |
| targetMajors | TEXT | Ngành mục tiêu (phân cách dấu phẩy) |

### Bảng `users`
| Cột | Kiểu | Mô tả |
|---|---|---|
| uid | TEXT (PK) | Firebase UID |
| email | TEXT | Email đăng ký |
| displayName | TEXT | Tên hiển thị |
| major | TEXT | Danh sách ngành (phân cách dấu phẩy) |

### Bảng `grades`
| Cột | Kiểu | Mô tả |
|---|---|---|
| id | INTEGER (PK) | ID tự tăng |
| subjectName | TEXT | Tên môn |
| credits | INTEGER | Số tín chỉ |
| score | REAL | Điểm số (0-10) |
| userId | TEXT | UID người dùng |

### Bảng `exams`
| Cột | Kiểu | Mô tả |
|---|---|---|
| id | INTEGER (PK) | ID tự tăng |
| name | TEXT | Tên kỳ thi |
| date | TEXT | Ngày thi |
| time | TEXT | Giờ thi |
| userId | TEXT | UID người dùng |

---

## 🎨 Thiết kế giao diện

### Bảng màu (University Institutional)
| Tên | Mã màu | Sử dụng |
|---|---|---|
| Primary Dark | `#0F2640` | AppBar, Header |
| Primary | `#1B3A5C` | Nút bấm, Icon active |
| Primary Light | `#2C5282` | Accent Dark Mode |
| Gold | `#C8A951` | Điểm nhấn sang trọng |
| Success | `#2E7D6F` | Trạng thái thành công |
| Error | `#C0392B` | Trạng thái lỗi |
| Background | `#F5F6FA` | Nền Light Mode |

### Typography
- **Font chính**: Google Fonts **Inter**
- **Heading**: 700 weight, letter-spacing -0.5
- **Body**: 400 weight, line-height 1.5
- **Caption**: 12px, secondary color

---

## 👥 Tác giả

- Sinh viên thực hiện dự án môn **Lập trình Mobile**

---

## 📄 License

Dự án này được phát triển cho mục đích học tập.
