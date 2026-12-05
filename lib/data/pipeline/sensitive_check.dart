/// Finance / payment / banking apps. Their notifications are never logged or sent anywhere.
/// ponytail: hand-picked list for India; user additions come with the Settings screen.
const defaultFinanceBlocklist = {
  'com.google.android.apps.nbu.paisa.user', // Google Pay
  'com.phonepe.app',
  'net.one97.paytm',
  'in.org.npci.upiapp', // BHIM
  'com.dreamplug.androidapp', // CRED
  'in.amazon.mShop.android.shopping.pay',
  'com.mobikwik_new',
  'com.freecharge.android',
  'com.sbi.lotusintouch', // YONO SBI
  'com.sbi.SBIFreedomPlus',
  'com.snapwork.hdfc',
  'com.hdfcbank.payzapp',
  'com.csam.icici.bank.imobile',
  'com.axis.mobile',
  'com.msf.kbank.mobile', // Kotak
  'com.kotak811mobilebankingapp.instantsavingsupiscanandpayrecharge',
  'com.bankofbaroda.mconnect',
  'com.idfcfirstbank.optimus',
  'com.fss.indus',
  'com.yesbank',
  'com.pnb.pnbone',
  'com.canarabank.mobility',
  'com.unionbank.ecommerce.mobile.android',
  'com.jupiter.money',
  'com.fi.money',
  'com.zerodha.kite3',
  'com.nextbillion.groww',
  'com.upstox.pro',
  'com.angelbroking.angelwealth',
};

final _sensitive = RegExp(
  [
    r'\botp\b',
    r'one[\s-]?time[\s-]?(password|pin|code)',
    r'verification code',
    r'security code',
    r'login code',
    r'\bpasscode\b',
    r'\bcvv\b',
    r'\bm?pin\b',
    r'\bdebited\b',
    r'\bcredited\b',
    r'\bwithdrawn\b',
    r'\btxn\b',
    r'\btransaction\b',
    r'\ba/c\b',
    r'\bacct\b',
    r'account\s*(no|number|ending|xx)',
    r'card\s*(no|number|ending)',
    r'\bx{2,}\d{3,}', // masked numbers like XX1234
    r'\*{2,}\d{3,}',
    r'\bupi\b',
    r'\bvpa\b',
    r'\bifsc\b',
    r'avl\.?\s*bal',
    r'available balance',
    r'payment (received|successful|failed|of)',
    r'\b(sent|received) rs\.?\s?\d',
  ].join('|'),
  caseSensitive: false,
);

/// True if the notification must never be logged, sent to Jev, or touched.
/// Runs before anything else in the pipeline, so before any network call.
bool isSensitive(
  String packageName,
  String title,
  String body, {
  Set<String> blocklist = defaultFinanceBlocklist,
}) => blocklist.contains(packageName) || _sensitive.hasMatch('$title\n$body');
