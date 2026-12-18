# Giữ lớp keo của flutter_rust_bridge và plugin Flutter.
#
# R8 không thấy chúng được gọi từ đâu (lời gọi đi qua JNI và qua danh sách plugin
# sinh lúc build), nên nếu không giữ thì app dựng xong vẫn cài được rồi sập ngay
# lần gọi lõi lịch đầu tiên.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.tsumind.tsulich.** { *; }

# `shared_preferences` dùng phản chiếu cho bộ chuyển đổi kiểu.
-keep class androidx.** { *; }
-dontwarn androidx.**

# Play Core: Flutter tham chiếu `PlayStoreDeferredComponentManager` để nạp
# "deferred component" qua Play, nhưng app này KHÔNG dùng tính năng đó và cố ý
# không phụ thuộc Play Core (ADR-0008: không SDK bên thứ ba có mạng). R8 thấy
# tham chiếu treo và TRƯỢT cả lượt dựng release - lỗi `Missing class
# com.google.android.play.core.*` ở task `minifyReleaseWithR8`.
#
# Cách đúng là bảo R8 bỏ qua chính những tham chiếu đó, KHÔNG phải thêm phụ
# thuộc Play Core: thêm nó là kéo một SDK có mạng vào app chỉ để dựng được.
# Mã nạp deferred component không bao giờ chạy vì app không khai component nào.
-dontwarn com.google.android.play.core.**
