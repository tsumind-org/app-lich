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
