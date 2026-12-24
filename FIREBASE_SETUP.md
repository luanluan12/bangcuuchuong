# Firebase cho Math Sprint

Ứng dụng có màn đăng nhập OTP và công tắc thông báo đẩy trong **Cài đặt**. Khi chưa cấu hình Firebase, ứng dụng vẫn mở được và chơi ở chế độ khách.

## Kết nối dự án

1. Tạo dự án tại https://console.firebase.google.com/ và cài Firebase CLI cùng FlutterFire CLI.
2. Trong terminal, tại thư mục `math_sprint`, chạy:

   ```sh
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure --project=YOUR_PROJECT_ID --platforms=android,ios
   flutter pub get
   flutter run
   ```

   Nếu `flutterfire` chưa được nhận diện, thêm thư mục pub-cache/bin vào PATH. Lệnh cấu hình sẽ thay `lib/firebase_options.dart` và tạo các tệp cấu hình nền tảng. Android hiện dùng application ID `com.example.math_sprint`. Hãy chọn bundle ID của ứng dụng trong Xcode cho iOS và đăng ký đúng ID khi cấu hình.

## Đăng nhập số điện thoại

- Trong Firebase Console, bật **Authentication → Sign-in method → Phone** và cho phép vùng SMS cần dùng. Kiểm tra hạn mức, chính sách thanh toán và chống lạm dụng của dự án.
- Android: thêm SHA-1 và SHA-256 của chứng chỉ debug và release vào ứng dụng trong Firebase. Lấy fingerprint bằng `gradlew signingReport` trong thư mục `android`.
- iOS: trên macOS, bật Push Notifications và Background Modes (Remote notifications) trong Xcode, cấu hình APNs key trong Firebase. Hoàn tất các bước xác thực iOS theo tài liệu Firebase.
- Có thể thêm số điện thoại thử nghiệm và OTP trong Firebase Console để kiểm thử mà không gửi SMS thật.

Người dùng đăng nhập trong Cài đặt. Phiên đăng nhập do Firebase Auth quản lý. Số điện thoại được Google xử lý trong quá trình xác thực. Với ứng dụng dành cho trẻ em, hãy để phụ huynh thực hiện và xem xét yêu cầu đồng ý, quyền riêng tư áp dụng cho sản phẩm.

## Thông báo đẩy

- Bật công tắc **Thông báo đẩy** trong Cài đặt và cấp quyền hệ điều hành. Trên iOS cần APNs và capability nêu trên. Android cần thiết bị có Google Play services phù hợp.
- Thiết bị đăng ký topic `math_sprint_updates` khi bật và hủy đăng ký khi tắt. Trong Firebase Console → Messaging, gửi thông báo tới topic này để thử trên các thiết bị đã đăng ký. Khi ứng dụng đang mở, nội dung hiển thị bằng thanh thông báo trong app.
- Topic dùng cho thông báo chung. Không gửi dữ liệu cá nhân qua topic. Gửi riêng từng tài khoản cần backend tin cậy quản lý token và Firebase Admin SDK. Không đưa khóa service account vào ứng dụng.
- Bản tích hợp push hiện dành cho Android và iOS. Web cần cấu hình VAPID và service worker riêng.

Đăng nhập không tự đồng bộ lịch sử học giữa thiết bị. Lịch sử hiện vẫn lưu trên máy.

Tài liệu chính thức

- https://firebase.google.com/docs/auth/flutter/phone-auth
- https://firebase.google.com/docs/cloud-messaging/flutter/get-started
- https://firebase.google.com/docs/cloud-messaging/flutter/receive-messages
