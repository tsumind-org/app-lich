/// Sổ tay ghi chú: giữ danh sách trong bộ nhớ và đồng bộ xuống kho mã hoá.
///
/// Mọi phép sửa đều ghi ngay xuống kho rồi mới báo giao diện vẽ lại. Làm ngược
/// lại - vẽ trước, ghi sau - sẽ có quãng mà màn hình nói một đằng và tệp nói
/// một nẻo, mà người dùng không có cách nào biết lượt ghi đã hỏng.
library;

import 'package:material_ui/material_ui.dart' show ChangeNotifier;

import '../models/ghi_chu.dart';
import 'kho_ghi_chu.dart';

/// Nguồn ghi chú cho toàn app.
class SoTay extends ChangeNotifier {
  /// Tạo sổ tay đọc ghi qua một [KhoGhiChu].
  SoTay(this._kho);

  final KhoGhiChu _kho;

  List<GhiChu> _danhSach = <GhiChu>[];
  bool _daNap = false;
  String? _loi;

  /// Toàn bộ ghi chú, đã sắp theo ngày neo tăng dần.
  List<GhiChu> get danhSach => List<GhiChu>.unmodifiable(_danhSach);

  /// Đã đọc kho xong chưa.
  bool get daNap => _daNap;

  /// Thông báo lỗi gần nhất, hoặc `null` khi mọi thứ bình thường.
  ///
  /// Có giá trị nghĩa là kho hỏng và dữ liệu cũ **không cứu được** - giao diện
  /// `MUST` hiện câu này chứ không im lặng cho qua.
  String? get loi => _loi;

  bool _docHong = false;

  /// Lượt đọc gần nhất hỏng: kho trên đĩa còn dữ liệu mà bộ nhớ thì rỗng.
  bool get docHong => _docHong;

  /// Đọc kho. Gọi một lần lúc khởi động; gọi lại sẽ đọc lại.
  Future<void> nap() async {
    try {
      _danhSach = _sapXep(await _kho.doc());
      _loi = null;
      _docHong = false;
    } on KhoHongException catch (loi) {
      _danhSach = <GhiChu>[];
      _loi = loi.message;
      _docHong = true;
    }
    _daNap = true;
    notifyListeners();
  }

  /// Màn sửa đang mở đặt hàm này để trả về bản nháp, `null` khi chưa gõ gì.
  GhiChu? Function()? banNhap;

  /// Lưu bản nháp đang gõ dở, nếu có.
  ///
  /// Gọi ngay trước khi giao gói cập nhật cho hệ điều hành: cài đè sẽ dừng tiến
  /// trình mà không hỏi, chữ chưa lưu là mất (`APP_INTEGRITY.md` mục 2.7).
  ///
  /// Trả `false` khi có bản nháp mà chưa lưu được. Kho đang đọc hỏng thì không
  /// ghi: lượt ghi nào cũng thay cả tệp, tức là xoá nốt dữ liệu cũ mà người
  /// dùng không hề yêu cầu.
  Future<bool> luuBanNhap() async {
    final GhiChu? nhap = banNhap?.call();
    if (nhap == null) {
      return true;
    }
    if (!_daNap || _docHong) {
      await nap();
    }
    if (_docHong) {
      return false;
    }
    await them(nhap);
    return _loi == null;
  }

  /// Thêm một ghi chú mới; đã có id đó thì thay chứ không nhân đôi.
  Future<void> them(GhiChu ghiChu) => _ghiLai(<GhiChu>[
    for (final GhiChu g in _danhSach)
      if (g.id != ghiChu.id) g,
    ghiChu,
  ]);

  /// Thay một ghi chú đã có; không có id đó thì không làm gì.
  Future<void> capNhat(GhiChu ghiChu) {
    if (!_danhSach.any((GhiChu g) => g.id == ghiChu.id)) {
      return Future<void>.value();
    }
    return _ghiLai(<GhiChu>[
      for (final GhiChu g in _danhSach)
        if (g.id == ghiChu.id) ghiChu else g,
    ]);
  }

  /// Xoá một ghi chú theo id.
  Future<void> xoa(String id) =>
      _ghiLai(<GhiChu>[for (final GhiChu g in _danhSach) if (g.id != id) g]);

  /// Bỏ hẳn kho và bắt đầu lại - dùng sau khi kho hỏng.
  Future<void> batDauLai() async {
    await _kho.xoa();
    _danhSach = <GhiChu>[];
    _loi = null;
    _docHong = false;
    notifyListeners();
  }

  /// Những ghi chú **neo đúng** vào một ngày dương lịch.
  ///
  /// Chỉ xét ngày neo, KHÔNG xét các lượt lặp: lượt lặp cần lõi lịch đổi âm
  /// sang dương nên nó là việc của lớp nhắc việc, không phải của lớp này.
  List<GhiChu> theoNgay(DateTime ngay) => <GhiChu>[
    for (final GhiChu g in _danhSach)
      if (g.namDuong == ngay.year && g.thangDuong == ngay.month && g.ngayDuong == ngay.day) g,
  ];

  /// Những ngày trong một tháng dương lịch có ghi chú neo vào.
  ///
  /// Trả [Set] để màn lịch tháng tra một lần cho cả lưới thay vì quét lại danh
  /// sách cho từng ô - lưới có tới 42 ô.
  Set<int> ngayCoGhiChu(int nam, int thang) => <int>{
    for (final GhiChu g in _danhSach)
      if (g.namDuong == nam && g.thangDuong == thang) g.ngayDuong,
  };

  Future<void> _ghiLai(List<GhiChu> moi) async {
    final List<GhiChu> sapXep = _sapXep(moi);
    try {
      await _kho.ghi(sapXep);
      _danhSach = sapXep;
      _loi = null;
      _docHong = false;
    } on KhoHongException catch (loi) {
      _loi = loi.message;
    }
    notifyListeners();
  }

  /// Sắp theo ngày neo tăng dần; cùng ngày thì theo lúc tạo.
  static List<GhiChu> _sapXep(List<GhiChu> nguon) {
    final List<GhiChu> ra = <GhiChu>[...nguon];
    ra.sort((GhiChu a, GhiChu b) {
      final int theoNgay = a.ngayNeo.compareTo(b.ngayNeo);
      return theoNgay != 0 ? theoNgay : a.taoLuc.compareTo(b.taoLuc);
    });
    return ra;
  }
}
