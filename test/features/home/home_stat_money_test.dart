import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/home/home_imports.dart';

void main() {
  test('dashboard tiles keep the fils instead of truncating', () {
    expect(HomeStatCard.formatMoney(2.691), '2.691');
    expect(HomeStatCard.formatMoney(0.9), '0.900');
    expect(HomeStatCard.formatMoney(51404.941), '51,404.941');
  });

  test('negative balances are grouped correctly', () {
    expect(HomeStatCard.formatMoney(-123456.5), '-123,456.500');
    expect(HomeStatCard.formatMoney(-0.0001), '0.000');
  });

  test('large and zero values', () {
    expect(HomeStatCard.formatMoney(0), '0.000');
    expect(HomeStatCard.formatMoney(1234567), '1,234,567.000');
  });
}
