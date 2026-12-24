/// Hai modal khoá của cổng phiên bản: "Cần cập nhật" và "Phiên bản không chính
/// thức" (`APP_INTEGRITY.md` mục 2.2, 2.3, 2.7).
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';
import '../../services/cau_cap_nhat.dart';
import '../../services/cong_phien_ban.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/leave_app_dialog.dart';
import 'huy_hieu_cap_nhat.dart';

/// Trang tải bản chính thức. App không bao giờ đưa người dùng tới GitHub
/// (`PRODUCT_POLICY.md` mục 3.10).
const String trangTai = 'lich.tsumind.com';

/// Phủ modal khoá lên toàn bộ app khi [cong] báo khoá.
///
/// Đặt ở `MaterialApp.builder`, tức là phía trên `Navigator` gốc: mọi màn và hộp
/// thoại đang mở đều nằm dưới. Phần bên dưới vẫn sống để không mất chữ đang gõ,
/// nhưng bị loại khỏi tiêu điểm và cây ngữ nghĩa.
class LopKhoaCapNhat extends StatefulWidget {
  /// Tạo lớp phủ.
  const LopKhoaCapNhat({required this.cong, required this.child, super.key});

  /// Bộ điều khiển cổng.
  final CongPhienBan cong;

  /// Phần còn lại của app.
  final Widget child;

  @override
  State<LopKhoaCapNhat> createState() => _LopKhoaCapNhatState();
}

class _LopKhoaCapNhatState extends State<LopKhoaCapNhat> {
  bool _khoa = false;

  /// Điều các màn của app báo gần nhất: còn màn để lùi hay không.
  bool _appLuiDuoc = false;

  @override
  void initState() {
    super.initState();
    widget.cong.addListener(_doiKhoa);
    _doiKhoa();
  }

  @override
  void dispose() {
    widget.cong.removeListener(_doiKhoa);
    super.dispose();
  }

  void _doiKhoa() {
    if (_khoa != widget.cong.khoa) {
      _khoa = widget.cong.khoa;
      _baoHe();
    }
  }

  // Khi khoá phải luôn nhận phím Quay lại. Để hệ tự xử lý thì app mở từ widget
  // hay thông báo bị huỷ activity, mất chữ đang gõ.
  void _baoHe() => unawaited(SystemNavigator.setFrameworkHandlesBack(_khoa || _appLuiDuoc));

  bool _nhanBao(NavigationNotification bao, {required bool cuaApp}) {
    if (cuaApp) {
      _appLuiDuoc = bao.canHandlePop;
    }
    // Chặn tại đây khi khoá, kể cả báo "không lùi được" của Navigator modal.
    return _khoa || !cuaApp;
  }

  @override
  Widget build(BuildContext context) {
    final CongPhienBan cong = widget.cong;
    return ListenableBuilder(
      listenable: cong,
      builder: (BuildContext context, Widget? child) {
        final bool khoa = cong.khoa;
        return Stack(
          children: <Widget>[
            ExcludeFocus(
              excluding: khoa,
              child: ExcludeSemantics(excluding: khoa, child: child),
            ),
            if (khoa)
              Positioned.fill(
                // Navigator riêng để hộp thoại xác nhận mở được PHÍA TRÊN modal.
                child: NotificationListener<NavigationNotification>(
                  onNotification: (NavigationNotification bao) => _nhanBao(bao, cuaApp: false),
                  child: ScaffoldMessenger(
                    child: HeroControllerScope.none(
                      child: Navigator(
                        onGenerateRoute: (RouteSettings settings) => PageRouteBuilder<void>(
                          pageBuilder: (_, _, _) => _ModalKhoa(cong: cong),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      child: NotificationListener<NavigationNotification>(
        onNotification: (NavigationNotification bao) => _nhanBao(bao, cuaApp: true),
        child: widget.child,
      ),
    );
  }
}

class _ModalKhoa extends StatelessWidget {
  const _ModalKhoa({required this.cong});

  final CongPhienBan cong;

  Future<void> _moTrangTai(BuildContext context) async {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ScaffoldMessengerState thongBao = ScaffoldMessenger.of(context);
    // Bản Play không được dẫn người dùng tới APK ngoài Play.
    if (cong.quaCuaHang) {
      await cong.moCuaHang();
      if (cong.loi == MaLoiCapNhat.cuaHang) {
        thongBao.showSnackBar(SnackBar(content: Text(strings.capNhatLoiCuaHang)));
      }
      return;
    }
    if (!await showLeaveAppDialog(context, address: trangTai)) {
      return;
    }
    if (!await cong.cau.moLienKet('https://$trangTai/')) {
      thongBao.showSnackBar(SnackBar(content: Text(strings.moLienKetLoi)));
    }
  }

  Future<void> _xuat(BuildContext context) async {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ScaffoldMessengerState thongBao = ScaffoldMessenger.of(context);
    final String? cau = switch (await cong.xuatDuLieu()) {
      KetQuaXuat.xong => strings.xuatXong,
      KetQuaXuat.trong => strings.xuatTrong,
      KetQuaXuat.thieu => strings.xuatThieu,
      KetQuaXuat.loi => strings.xuatLoi,
      KetQuaXuat.boQua => null,
    };
    if (cau != null) {
      thongBao.showSnackBar(SnackBar(content: Text(cau)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ThemeData theme = Theme.of(context);

    return ListenableBuilder(
      listenable: cong,
      builder: (BuildContext context, Widget? _) {
        final bool khongChinhThuc = cong.khongChinhThuc;
        final String tieuDe = khongChinhThuc
            ? strings.khongChinhThucTieuDe
            : strings.capNhatTieuDe;

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Spacing.x6),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Semantics(
                    scopesRoute: true,
                    namesRoute: true,
                    explicitChildNodes: true,
                    label: tieuDe,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Center(
                          child: khongChinhThuc
                              ? Icon(
                                  Icons.gpp_bad_outlined,
                                  size: 56,
                                  color: theme.colorScheme.error,
                                )
                              : HuyHieuCapNhat(soBanCham: cong.soBanCham, co: 56),
                        ),
                        const SizedBox(height: Spacing.x4),
                        Semantics(
                          header: true,
                          child: Text(
                            tieuDe,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        const SizedBox(height: Spacing.x3),
                        Text(
                          khongChinhThuc
                              ? (cong.quaCuaHang
                                    ? strings.khongChinhThucThanPlay
                                    : strings.khongChinhThucThan)
                              : strings.capNhatThan(cong.canLen ?? '', cong.phienBan),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: Spacing.x6),
                        if (khongChinhThuc) ...<Widget>[
                          FilledButton(
                            autofocus: true,
                            onPressed: () => _moTrangTai(context),
                            child: Text(strings.khongChinhThucTai),
                          ),
                          const SizedBox(height: Spacing.x2),
                          _nutXuat(context, strings),
                        ] else
                          ..._theoBuoc(context, strings, theme),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _nutXuat(BuildContext context, ChuoiTsuLich strings) => OutlinedButton(
    onPressed: () => _xuat(context),
    child: Text(strings.capNhatXuatDuLieu),
  );

  List<Widget> _theoBuoc(BuildContext context, ChuoiTsuLich strings, ThemeData theme) {
    const Widget cach = SizedBox(height: Spacing.x2);
    switch (cong.buoc) {
      case BuocCapNhat.cho:
        return <Widget>[
          FilledButton(
            autofocus: true,
            onPressed: cong.capNhat,
            child: Text(strings.capNhatNgay),
          ),
          cach,
          _nutXuat(context, strings),
        ];

      case BuocCapNhat.tai:
        final int tong = cong.tong;
        return <Widget>[
          LinearProgressIndicator(value: tong > 0 ? cong.daNhan / tong : null),
          cach,
          Text(
            tong > 0
                ? strings.capNhatDangTai(
                    _mb(cong.daNhan),
                    _mb(tong),
                    '${cong.daNhan * 100 ~/ tong}',
                  )
                : strings.capNhatDangChuanBi,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Spacing.x4),
          OutlinedButton(
            autofocus: true,
            onPressed: cong.huy,
            child: Text(strings.buttonCancel),
          ),
        ];

      // Không có nút nào ở đây, và không kẹt: phía Android tự bỏ phiên cài
      // không có kết quả sau 60 giây app ở trước mặt (`BoCaiDat.kt`).
      case BuocCapNhat.cai:
        return <Widget>[
          const LinearProgressIndicator(),
          cach,
          Semantics(
            liveRegion: true,
            child: Text(strings.capNhatDangCai, textAlign: TextAlign.center),
          ),
        ];

      case BuocCapNhat.loi:
        return <Widget>[
          Semantics(
            liveRegion: true,
            child: Text(
              switch (cong.loi) {
                MaLoiCapNhat.mang => strings.capNhatLoiMang,
                MaLoiCapNhat.saiGoi => strings.capNhatLoiGoi,
                MaLoiCapNhat.boNho => strings.capNhatLoiBoNho,
                MaLoiCapNhat.chuaChoPhep => strings.capNhatLoiQuyen,
                MaLoiCapNhat.luuNhap => strings.capNhatLoiLuuNhap,
                MaLoiCapNhat.cuaHang => strings.capNhatLoiCuaHang,
                _ => strings.capNhatLoiKhac,
              },
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
          const SizedBox(height: Spacing.x4),
          FilledButton(
            autofocus: true,
            onPressed: cong.capNhat,
            child: Text(strings.buttonRetry),
          ),
          cach,
          if (!cong.quaCuaHang) ...<Widget>[
            TextButton(
              onPressed: () => _moTrangTai(context),
              child: Text(strings.capNhatTaiThuCong),
            ),
            cach,
          ],
          _nutXuat(context, strings),
        ];
    }
  }

  /// Dấu phẩy thập phân theo cách viết số của tiếng Việt.
  static String _mb(int byte) =>
      (byte / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',');
}
