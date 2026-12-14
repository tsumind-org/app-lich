/// Test lớp sổ tay và lớp bóc JSON của kho ghi chú.
///
/// Phần mã hoá thật nằm ở Kotlin (`KhoAnToan.kt`) nên không test được trên máy
/// dựng; test ở đây lo phần Dart: bóc dữ liệu hỏng, giữ thứ tự, và ca **kho
/// hỏng** - ca mà bỏ qua thì người dùng mất ghi chú mà app vẫn tươi cười.
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsulich/models/ghi_chu.dart';
import 'package:tsulich/services/kho_ghi_chu.dart';
import 'package:tsulich/services/so_tay.dart';

GhiChu taoGhiChu({
  required String id,
  String tieuDe = 'Giỗ ông nội',
  int nam = 2026,
  int thang = 12,
  int ngay = 14,
  KieuLap kieuLap = KieuLap.khongLap,
  int taoLuc = 0,
}) {
  return GhiChu(
    id: id,
    tieuDe: tieuDe,
    noiDung: '',
    namDuong: nam,
    thangDuong: thang,
    ngayDuong: ngay,
    thangAm: 11,
    ngayAm: 6,
    amNhuan: false,
    kieuLap: kieuLap,
    nhac: false,
    baoTruoc: 0,
    gio: 7,
    phut: 0,
    taoLuc: DateTime.fromMillisecondsSinceEpoch(taoLuc),
    suaLuc: DateTime.fromMillisecondsSinceEpoch(taoLuc),
  );
}

void main() {
  group('bocJson', () {
    test('đi vòng tròn: ghi ra rồi đọc lại được đúng từng trường', () {
      final GhiChu goc = taoGhiChu(id: 'a', kieuLap: KieuLap.hangNamAm).sua(
        noiDung: 'Nhớ mua hoa',
        nhac: true,
        baoTruoc: 2,
        gio: 18,
        phut: 30,
      );

      final List<GhiChu> doc = bocJson(jsonEncode(<Object>[goc.toJson()]));

      expect(doc, hasLength(1));
      expect(doc.first.id, 'a');
      expect(doc.first.tieuDe, 'Giỗ ông nội');
      expect(doc.first.noiDung, 'Nhớ mua hoa');
      expect(doc.first.kieuLap, KieuLap.hangNamAm);
      expect(doc.first.nhac, isTrue);
      expect(doc.first.baoTruoc, 2);
      expect(doc.first.gio, 18);
      expect(doc.first.phut, 30);
    });

    test('một phần tử hỏng bị bỏ qua, phần còn lại vẫn đọc được', () {
      final String tho = jsonEncode(<Object>[
        taoGhiChu(id: 'a').toJson(),
        'không phải là một đối tượng',
        <String, Object?>{'tieuDe': 'thiếu id'},
        taoGhiChu(id: 'b').toJson(),
      ]);

      final List<GhiChu> doc = bocJson(tho);

      expect(doc.map((GhiChu g) => g.id), <String>['a', 'b']);
    });

    test('mã kiểu lặp lạ thì coi như không lặp, không ném lỗi', () {
      final Map<String, Object?> json = taoGhiChu(id: 'a').toJson();
      json['kieuLap'] = 'kieu_la_hoac_cua_ban_moi_hon';

      expect(bocJson(jsonEncode(<Object>[json])).first.kieuLap, KieuLap.khongLap);
    });

    test('JSON sai khuôn hẳn thì ném KhoHongException, không trả rỗng', () {
      // Trả rỗng ở đây là ca nguy hiểm: người dùng thấy sổ tay trắng tinh và
      // tưởng mình chưa từng ghi gì.
      expect(() => bocJson('{'), throwsA(isA<KhoHongException>()));
      expect(() => bocJson('{"khong": "phai mang"}'), throwsA(isA<KhoHongException>()));
    });
  });

  group('SoTay', () {
    test('nạp xong thì sắp theo ngày neo tăng dần', () async {
      final SoTay soTay = SoTay(
        KhoGhiChuBoNho(<GhiChu>[
          taoGhiChu(id: 'sau', ngay: 20),
          taoGhiChu(id: 'truoc', ngay: 2),
        ]),
      );

      await soTay.nap();

      expect(soTay.danhSach.map((GhiChu g) => g.id), <String>['truoc', 'sau']);
      expect(soTay.loi, isNull);
    });

    test('thêm, sửa, xoá đều ghi xuống kho chứ không chỉ đổi trong bộ nhớ', () async {
      final KhoGhiChuBoNho kho = KhoGhiChuBoNho();
      final SoTay soTay = SoTay(kho);
      await soTay.nap();

      await soTay.them(taoGhiChu(id: 'a'));
      expect((await kho.doc()).map((GhiChu g) => g.id), <String>['a']);

      await soTay.capNhat(taoGhiChu(id: 'a', tieuDe: 'Giỗ bà').sua(suaLuc: DateTime(2026)));
      expect((await kho.doc()).first.tieuDe, 'Giỗ bà');

      await soTay.xoa('a');
      expect(await kho.doc(), isEmpty);
    });

    test('sửa một id không có thì không làm gì', () async {
      final SoTay soTay = SoTay(KhoGhiChuBoNho(<GhiChu>[taoGhiChu(id: 'a')]));
      await soTay.nap();

      await soTay.capNhat(taoGhiChu(id: 'khong-co'));

      expect(soTay.danhSach.map((GhiChu g) => g.id), <String>['a']);
    });

    test('kho hỏng thì báo lỗi ra ngoài, KHÔNG im lặng hiện sổ tay rỗng', () async {
      final KhoGhiChuBoNho kho = KhoGhiChuBoNho(<GhiChu>[taoGhiChu(id: 'a')])..hong = true;
      final SoTay soTay = SoTay(kho);

      await soTay.nap();

      expect(soTay.danhSach, isEmpty);
      expect(soTay.loi, isNotNull);
      expect(soTay.daNap, isTrue);
    });

    test('bắt đầu lại thì xoá kho và xoá cả lỗi', () async {
      final KhoGhiChuBoNho kho = KhoGhiChuBoNho(<GhiChu>[taoGhiChu(id: 'a')])..hong = true;
      final SoTay soTay = SoTay(kho);
      await soTay.nap();
      expect(soTay.loi, isNotNull);

      await soTay.batDauLai();

      expect(soTay.loi, isNull);
      expect(await kho.doc(), isEmpty);
    });

    test('tra ngày có ghi chú trả đúng tập ngày của tháng đó', () async {
      final SoTay soTay = SoTay(
        KhoGhiChuBoNho(<GhiChu>[
          taoGhiChu(id: 'a', nam: 2026, thang: 12, ngay: 3),
          taoGhiChu(id: 'b', nam: 2026, thang: 12, ngay: 3),
          taoGhiChu(id: 'c', nam: 2026, thang: 12, ngay: 25),
          taoGhiChu(id: 'd', nam: 2027, thang: 1, ngay: 5),
        ]),
      );
      await soTay.nap();

      expect(soTay.ngayCoGhiChu(2026, 12), <int>{3, 25});
      expect(soTay.theoNgay(DateTime(2026, 12, 3)).map((GhiChu g) => g.id), <String>['a', 'b']);
      expect(soTay.theoNgay(DateTime(2026, 12, 4)), isEmpty);
    });
  });
}
