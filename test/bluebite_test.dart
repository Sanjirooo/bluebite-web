import 'dart:io';
import 'package:bluebite/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory folder;
  setUp(() async {
    folder = await Directory.systemTemp.createTemp('bluebite_test');
    Hive.init(folder.path);
    await bukaDatabase();
    cart.clear();
    pelangganAktif = {'name': 'Tes', 'phone': '080000000000', 'address': 'Jakarta'};
  });
  tearDown(() async {
    await Hive.close();
    cart.clear();
    await folder.delete(recursive: true);
  });

  test('Varian pedas berbagi stok dan item identik digabung', () {
    final nasi = menus.get('nasi');
    tambahKeranjang(nasi, 'Sedang', 2);
    tambahKeranjang(nasi, 'Sedang', 1);
    tambahKeranjang(nasi, 'Pedas', 17);
    tambahKeranjang(nasi, 'Tidak Pedas', 1);
    expect(cart.length, 2);
    expect(dalamCart('nasi'), 20);
    expect(stok(nasi), 20);
    expect(totalPrice, 500000);
  });

  test(
    'Stok kurang, harga berubah, dan menu terhapus mencegah checkout',
    () async {
      final nasi = Map.of(menus.get('nasi') as Map);
      tambahKeranjang(nasi, 'Sedang', 3);
      await menus.put('nasi', {...nasi, 'stock': 2});
      await expectLater(simpanPesanan('Tunai'), throwsStateError);
      await menus.put('nasi', {...nasi, 'price': 27500});
      await expectLater(simpanPesanan('Tunai'), throwsStateError);
      await menus.delete('nasi');
      await expectLater(simpanPesanan('Tunai'), throwsStateError);
      expect(cart.length, 1);
      expect(orders.length, 0);
    },
  );

  test(
    'Pembayaran, total, stok dan riwayat bertahan setelah Hive dibuka ulang',
    () async {
      tambahKeranjang(menus.get('nasi'), 'Pedas', 2);
      tambahKeranjang(menus.get('mie'), 'Sedang', 1);
      await simpanPesanan('Transfer Bank');
      await expectLater(simpanPesanan('Transfer Bank'), throwsStateError);
      await Hive.close();
      await bukaDatabase();
      expect(orders.length, 1);
      final o = orders.values.single;
      expect(o['totalPrice'], 70000);
      expect(formatRupiah(o['totalPrice']), 'Rp70.000');
      expect(o['paymentMethod'], 'Transfer Bank');
      expect(stok(menus.get('nasi')), 18);
      expect(stok(menus.get('mie')), 14);
      await menus.delete('nasi');
      expect(o['items'].first['name'], 'Nasi Goreng');
      expect(o['items'].first['price'], 25000);
      expect(cart, isEmpty);
    },
  );

  test('Batal dua kali mengembalikan stok hanya sekali', () async {
    tambahKeranjang(menus.get('nasi'), 'Pedas', 3);
    await simpanPesanan('QRIS');
    final id = orders.keys.single;
    expect(stok(menus.get('nasi')), 17);
    await simpanStatus(id, 'Processing');
    await simpanStatus(id, 'Ready');
    await simpanStatus(id, 'Cancelled');
    await simpanStatus(id, 'Cancelled');
    expect(stok(menus.get('nasi')), 20);
    expect(orders.get(id)['paymentStatus'], 'Dibatalkan');
  });

  test('Pesanan selesai tidak dapat dibatalkan', () async {
    tambahKeranjang(menus.get('nasi'), 'Pedas', 1);
    await simpanPesanan('Tunai');
    final id = orders.keys.single;
    await simpanStatus(id, 'Completed');
    expect(orders.get(id)['orderStatus'], 'New');
    await simpanStatus(id, 'Processing');
    await simpanStatus(id, 'Ready');
    await simpanStatus(id, 'Completed');
    await simpanStatus(id, 'Cancelled');
    expect(orders.get(id)['orderStatus'], 'Completed');
    expect(stok(menus.get('nasi')), 19);
  });

  test('Jadwal ambil mengikuti jam buka dan batas tiga hari', () {
    final kini = DateTime.utc(2026, 12, 1, 9);
    expect(masalahJadwal(DateTime.utc(2026, 12, 1, 12), kini), isNull);
    expect(masalahJadwal(DateTime.utc(2026, 12, 1, 8), kini), isNotNull);
    expect(masalahJadwal(DateTime.utc(2026, 12, 2, 22), kini), isNotNull);
    expect(masalahJadwal(DateTime.utc(2026, 12, 5, 12), kini), isNotNull);
  });

  test('Menu kosong milik admin tidak diisi lagi setelah restart', () async {
    for (final m in daftarMenu) {
      await menus.delete(m['id']);
    }
    await Hive.close();
    await bukaDatabase();
    expect(daftarMenu, isEmpty);
  });
}
