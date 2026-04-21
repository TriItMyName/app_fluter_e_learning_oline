class ApiConfig {
  // Đặt là `true` khi bạn cần server có thể truy cập từ internet (ví dụ: dùng ngrok cho MoMo callback)
  // Đặt là `false` khi bạn test trên máy ảo Android và server backend chạy trên cùng máy tính.
  static const bool useNgrok = false; // <-- Bật true để MoMo có thể callback

  // URL cho server local khi chạy trên máy ảo Android
  static const String localUrl = "http://10.0.2.2:3000/api";

  // URL public của bạn từ ngrok (đã được cập nhật)
  static const String ngrokUrl = "https://ungenerable-madelene-unpsychic.ngrok-free.dev/api";

  // Getter để tự động chọn URL phù hợp
  static String get baseUrl => useNgrok ? ngrokUrl : localUrl;
}
