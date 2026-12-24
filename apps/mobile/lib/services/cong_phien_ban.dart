/// Bộ điều khiển cổng phiên bản (`docs/ARCHITECTURE.md` mục 12).
///
/// Giữ trạng thái khoá, lịch kiểm bản kê, và luồng cập nhật một chạm. Giao diện
/// ở `features/update/`.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show PredictiveBackEvent;
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ghi_chu.dart';
import 'cau_cap_nhat.dart';
import 'luat_phien_ban.dart';
import 'so_tay.dart';

/// Bước của luồng cập nhật trong modal.
enum BuocCapNhat {
  /// Chờ người dùng bấm.
  cho,

  /// Đang tải mô tả gói hoặc gói.
  tai,

  /// Đã giao gói cho Android.
  cai,

  /// Dừng vì lỗi, xem [CongPhienBan.loi].
  loi,
}

/// Kết quả của nút Xuất dữ liệu.
enum KetQuaXuat {
  /// Đã ghi tệp.
  xong,

  /// Người dùng bỏ ngang ở bộ chọn tệp.
  boQua,

  /// Sổ tay không có gì.
  trong,

  /// Đã ghi chữ đang gõ, nhưng ghi chú cũ không đọc được nên không có trong tệp.
  thieu,

  /// Không ghi được.
  loi,
}

/// Trạng thái và hành vi của cổng phiên bản.
///
/// Phải gọi [gan] trước `runApp`: hệ điều hành báo nút Quay lại cho các quan sát
/// viên theo thứ tự đăng ký, và lớp này phải chặn nó trước `Navigator` khi app
/// đang khoá, nếu không các màn bên dưới modal bị đóng dần.
class CongPhienBan extends ChangeNotifier with WidgetsBindingObserver {
  /// Tạo bộ điều khiển.
  CongPhienBan({
    required this.phienBan,
    required this.soTay,
    this.cau = const CauCapNhatKenh(),
    this.luat = const LuatPhienBanRust(),
    this.sanSang,
    this.dongHo = DateTime.now,
    this.quaCuaHang = false,
  });

  /// Kiểm lại định kỳ khi app đang chạy.
  static const Duration chuKy = Duration(hours: 6);

  /// Ở nền từ chừng này trở lên thì kiểm lại khi quay về.
  static const Duration nguongNen = Duration(minutes: 30);

  static const String _khoaTab = 'cap_nhat.tab_mo_lai';

  /// Phiên bản đang chạy.
  final String phienBan;

  /// Sổ tay: nguồn của Xuất dữ liệu và bản nháp phải lưu trước khi cài.
  final SoTay soTay;

  /// Cầu sang Android.
  final CauCapNhat cau;

  /// Phần quyết định trong lõi Rust.
  final LuatPhienBan luat;

  /// Chờ lõi Rust nạp xong; `null` khi không cần chờ.
  final Future<void> Function()? sanSang;

  /// Đồng hồ, test thay được.
  final DateTime Function() dongHo;

  /// Bản Google Play: cập nhật là mở trang của app trong Play, không tự tải.
  final bool quaCuaHang;

  /// Tab đang mở, `HomeShell` cập nhật; mở lại đúng tab này sau khi cập nhật.
  int? tabDangMo;

  String? _canLen;
  int _soBanCham = 0;
  bool _khongChinhThuc = false;
  BuocCapNhat _buoc = BuocCapNhat.cho;
  MaLoiCapNhat? _loi;
  int _daNhan = 0;
  int _tong = 0;

  /// Đổi mỗi lần bắt đầu hoặc huỷ, để lượt cũ biết mình đã bị bỏ.
  int _luot = 0;

  /// Bản nháp đã nằm trong tệp xuất: cài tiếp được dù kho không ghi được.
  bool _nhapDaXuat = false;

  Timer? _hen;
  DateTime? _vaoNen;
  Future<void>? _dangKiem;
  bool _daDong = false;

  /// Phiên bản phải cập nhật lên, `null` khi không cần.
  String? get canLen => _canLen;

  /// Số bản phát hành mới hơn bản đang chạy.
  int get soBanCham => _soBanCham;

  /// Bản đang chạy bị ký lại hoặc không đọc được chữ ký.
  bool get khongChinhThuc => _khongChinhThuc;

  /// App đang bị một modal khoá phủ lên.
  bool get khoa => _khongChinhThuc || _canLen != null;

  /// Bước hiện tại của luồng cập nhật.
  BuocCapNhat get buoc => _buoc;

  /// Lý do dừng, chỉ có nghĩa ở [BuocCapNhat.loi].
  MaLoiCapNhat? get loi => _loi;

  /// Số byte đã tải.
  int get daNhan => _daNhan;

  /// Kích thước gói, 0 khi chưa biết.
  int get tong => _tong;

  bool get _dangCapNhat => _buoc == BuocCapNhat.tai || _buoc == BuocCapNhat.cai;

  /// Đăng ký quan sát vòng đời.
  void gan() => WidgetsBinding.instance.addObserver(this);

  /// Áp bản đệm ngay rồi kiểm qua mạng. Gọi sau khung hình đầu.
  Future<void> batDau() async {
    _hen ??= Timer.periodic(chuKy, (_) => unawaited(kiem()));
    if (!await cau.banChinhThuc()) {
      _khongChinhThuc = true;
      _bao();
    }
    try {
      await sanSang?.call();
      _ap(_hoi(null, await _docDem()));
    } on Object catch (loi) {
      // Lõi không nạp được thì màn lịch đã báo lỗi; cổng im lặng, không khoá.
      debugPrint('Không áp được bản kê đệm: $loi');
    }
    await kiem();
  }

  /// Một lượt kiểm qua mạng; lượt đang chạy thì dùng chung.
  Future<void> kiem() => _dangKiem ??= _kiem().whenComplete(() => _dangKiem = null);

  Future<void> _kiem() async {
    try {
      await sanSang?.call();
      TepCoChuKy? moi;
      try {
        moi = await cau.taiBanKe(phienBan);
      } on LoiCapNhat {
        // Không mạng: quyết định theo bản đệm còn hạn.
      }
      final QuyetDinh ra = _hoi(moi, await _docDem());
      _ap(ra);
      if (ra.luuBanMoi && moi != null) {
        await cau.luuDem(moi);
      }
    } on Object catch (loi) {
      debugPrint('Không kiểm được bản kê: $loi');
    }
  }

  Future<TepCoChuKy?> _docDem() async {
    try {
      return await cau.docDem();
    } on LoiCapNhat {
      return null;
    }
  }

  QuyetDinh _hoi(TepCoChuKy? moi, TepCoChuKy? dem) =>
      luat.quyetDinh(moi: moi, dem: dem, bayGio: dongHo(), phienBan: phienBan);

  void _ap(QuyetDinh moi) {
    // Đang tải hay đang cài thì giữ nguyên đích: đổi giữa chừng là cài một đằng,
    // màn hình nói một nẻo.
    if (_dangCapNhat || (moi.canLen == _canLen && moi.soBanCham == _soBanCham)) {
      return;
    }
    _nhapDaXuat = false;
    _canLen = moi.canLen;
    _soBanCham = moi.soBanCham;
    _bao();
  }

  /// Mở trang của app trong Google Play để người dùng cập nhật ở đó.
  ///
  /// Play dừng tiến trình khi cài đè nên phải lưu bản nháp trước. Lưu hỏng thì dừng,
  /// trừ bản không chính thức: Play là lối ra duy nhất của nó.
  Future<void> moCuaHang() async {
    MaLoiCapNhat? ma;
    final bool daLuu = await soTay.luuBanNhap() || _nhapDaXuat;
    if (!daLuu && !_khongChinhThuc) {
      ma = MaLoiCapNhat.luuNhap;
    } else if (!await cau.moCuaHang()) {
      ma = MaLoiCapNhat.cuaHang;
    }
    _loi = ma;
    _buoc = ma == null ? BuocCapNhat.cho : BuocCapNhat.loi;
    _bao();
  }

  /// Tải, kiểm, giao cho Android cài. Không hỏi lại (`PRODUCT_POLICY.md` 3.9).
  Future<void> capNhat() async {
    final String? dich = _canLen;
    if (dich == null || _dangCapNhat) {
      return;
    }
    if (quaCuaHang) {
      await moCuaHang();
      return;
    }
    final int luot = ++_luot;
    _buoc = BuocCapNhat.tai;
    _loi = null;
    _daNhan = 0;
    _tong = 0;
    _bao();

    try {
      await _taiVaCai(dich, luot);
    } on Object catch (loi) {
      if (luot != _luot) {
        return;
      }
      final MaLoiCapNhat ma = loi is LoiCapNhat ? loi.ma : MaLoiCapNhat.khac;
      _buoc = ma == MaLoiCapNhat.huy ? BuocCapNhat.cho : BuocCapNhat.loi;
      _loi = ma;
      _bao();
      await _boTabMoLai();
    }
  }

  Future<void> _taiVaCai(String dich, int luot) async {
    void conHieuLuc() {
      if (luot != _luot) {
        throw const LoiCapNhat(MaLoiCapNhat.huy);
      }
    }

    final String kienTruc = await cau.kienTruc();
    final DiaChiGoi diaChi = luat.diaChi(
      dich: dich,
      phienBan: phienBan,
      kienTruc: kienTruc,
    );
    conHieuLuc();
    final TepCoChuKy moTa = await cau.taiMoTa(diaChi.moTa, diaChi.chuKy, phienBan);
    conHieuLuc();
    final GoiCapNhat goi = luat.kiemMoTa(
      moTa: moTa,
      dich: dich,
      phienBan: phienBan,
      kienTruc: kienTruc,
    );
    _tong = goi.kichThuoc;
    _bao();
    await cau.taiGoi(
      diaChi: diaChi.goi,
      kichThuoc: goi.kichThuoc,
      sha256: goi.sha256,
      phienBan: phienBan,
      tienTrinh: (int daNhan) {
        if (luot == _luot) {
          _daNhan = daNhan;
          _bao();
        }
      },
    );
    conHieuLuc();
    _buoc = BuocCapNhat.cai;
    _bao();
    await _luuTruocKhiCai();
    // Từ chối quyền thì vẫn cài: người dùng tự mở lại từ màn hình chính.
    await cau.xinQuyenBaoMoLai();
    // Cài đè thì Android dừng tiến trình trước khi lời gọi này kịp trả về.
    await cau.caiGoi(goi.sha256);
  }

  /// Nút Huỷ khi đang tải: về modal ngay, app vẫn khoá.
  Future<void> huy() async {
    if (_buoc != BuocCapNhat.tai) {
      return;
    }
    _luot++;
    _buoc = BuocCapNhat.cho;
    _bao();
    try {
      await cau.huyTai();
    } on LoiCapNhat {
      // Lượt tải cũ tự dừng khi hết hạn chờ; kết quả của nó đã bị bỏ.
    }
  }

  /// Lưu mọi ghi chú ra một tệp JSON ở nơi người dùng chọn.
  Future<KetQuaXuat> xuatDuLieu() async {
    if (!soTay.daNap || soTay.docHong) {
      try {
        await soTay.nap();
      } on Object {
        return KetQuaXuat.loi;
      }
    }
    // Ghép bản nháp từ bộ nhớ, không ghi kho: xuất tệp chỉ được đọc.
    final GhiChu? nhap = soTay.banNhap?.call();
    final List<GhiChu> ghiChu = <GhiChu>[
      for (final GhiChu g in soTay.danhSach)
        if (g.id != nhap?.id) g,
      ?nhap,
    ];
    if (ghiChu.isEmpty) {
      return soTay.docHong ? KetQuaXuat.loi : KetQuaXuat.trong;
    }
    final DateTime luc = dongHo();
    String hai(int so) => so.toString().padLeft(2, '0');
    try {
      final bool daLuu = await cau.xuatDuLieu(
        tenTep: 'tsulich-so-tay-${luc.year}${hai(luc.month)}${hai(luc.day)}.json',
        noiDung: const JsonEncoder.withIndent('  ').convert(<String, Object>{
          'ungDung': 'tsulich',
          'phienBan': phienBan,
          'xuatLuc': luc.toUtc().toIso8601String(),
          'ghiChu': <Map<String, Object?>>[for (final GhiChu g in ghiChu) g.toJson()],
        }),
      );
      if (!daLuu) {
        return KetQuaXuat.boQua;
      }
      _nhapDaXuat = true;
      return soTay.docHong ? KetQuaXuat.thieu : KetQuaXuat.xong;
    } on LoiCapNhat {
      return KetQuaXuat.loi;
    }
  }

  Future<void> _luuTruocKhiCai() async {
    if (!await soTay.luuBanNhap() && !_nhapDaXuat) {
      throw const LoiCapNhat(MaLoiCapNhat.luuNhap);
    }
    final int? tab = tabDangMo;
    if (tab != null) {
      await (await SharedPreferences.getInstance()).setInt(_khoaTab, tab);
    }
  }

  static Future<void> _boTabMoLai() async =>
      (await SharedPreferences.getInstance()).remove(_khoaTab);

  /// Tab phải mở lại sau cập nhật, đọc một lần rồi xoá.
  static Future<int?> layTabMoLai() async {
    final int? tab = (await SharedPreferences.getInstance()).getInt(_khoaTab);
    if (tab != null) {
      await _boTabMoLai();
    }
    return tab;
  }

  void _bao() {
    if (!_daDong) {
      notifyListeners();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        final DateTime? tu = _vaoNen;
        _vaoNen = null;
        if (tu != null && dongHo().difference(tu) >= nguongNen) {
          unawaited(kiem());
        }
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _vaoNen ??= dongHo();
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  // Khi khoá, Quay lại đưa app xuống nền (`APP_INTEGRITY.md` mục 2.2) thay vì
  // đóng dần các màn nằm dưới modal. Không để hệ tự đóng: activity bị huỷ là mất
  // chữ đang gõ.
  @override
  Future<bool> didPopRoute() async {
    final bool dangKhoa = khoa;
    if (dangKhoa) {
      await cau.xuongNen();
    }
    return dangKhoa;
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) => khoa;

  @override
  void handleCommitBackGesture() => unawaited(cau.xuongNen());

  @override
  void dispose() {
    _daDong = true;
    _hen?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
