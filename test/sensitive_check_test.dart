import 'package:doorman/data/pipeline/sensitive_check.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const shop = 'com.application.zomato';

  test('blocklisted finance apps are sensitive regardless of text', () {
    expect(
      isSensitive('com.phonepe.app', 'Cashback!', 'Win up to 100'),
      isTrue,
    );
  });

  test('user additions extend the blocklist', () {
    expect(
      isSensitive('com.my.bank', 'Hi', 'Hello', blocklist: {'com.my.bank'}),
      isTrue,
    );
  });

  for (final text in [
    'Your OTP is 482913',
    '482913 is your one-time password',
    'Use verification code 1234',
    'Rs 499.00 debited from A/c XX1234',
    'INR 2,000 credited to your account',
    'Txn of Rs.250 at AMAZON',
    'Card ending 4321 used',
    'Avl Bal: Rs 10,000',
    'Payment received from Rahul',
    'UPI request of Rs 100',
    'Do not share your MPIN',
  ]) {
    test('sensitive: $text', () => expect(isSensitive(shop, '', text), isTrue));
  }

  for (final text in [
    'Hurry! Biryani ₹200, was ₹220',
    'Your order is out for delivery',
    'Flat 50% off on pizzas tonight',
    'Rahul sent you a message',
    'Optimize your spinach intake', // "opt" substring must not match otp
  ]) {
    test(
      'not sensitive: $text',
      () => expect(isSensitive(shop, 'Offer', text), isFalse),
    );
  }
}
