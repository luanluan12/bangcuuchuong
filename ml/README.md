# Nhận diện chữ số viết tay

Ứng dụng Android/iOS dùng mô hình CNN TensorFlow Lite trong
`assets/models/digits.tflite`. Nét vẽ được chuyển thành ảnh xám 28×28,
căn giữa và chạy trên thiết bị. Kết quả có độ tin cậy thấp được yêu cầu vẽ lại.
Trên web hoặc khi thư viện native không tải được, ứng dụng chạy cùng mạng
CNN bằng Dart với trọng số đã xuất kèm.

Mô hình được huấn luyện bằng MNIST và các nét tổng hợp cho số 1 và 4.
Điểm kiểm tra MNIST của lần huấn luyện này là 99,05%. Kết quả này chưa đo
độ chính xác trên nét vẽ thực tế của người dùng. Các số nhiều chữ số được
tách theo khoảng cách giữa các nét.

## Huấn luyện lại

Dùng Python 3.11 trong môi trường ảo, tại thư mục gốc dự án.

```sh
python -m pip install tensorflow==2.15.1
python ml/train_digits.py
python ml/export_portable.py
python ml/verify_digits.py
```

Lần đầu huấn luyện cần mạng để tải MNIST. Mô hình có sẵn trong dự án để
chạy ứng dụng offline. Sau khi đổi mô hình, chạy lại `flutter pub get` và
khởi động lại ứng dụng.
