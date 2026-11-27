/// تبدیل ارقام انگلیسی به ارقام فارسی
String fa(Object? value) {
  const en = '0123456789';
  const fa = '۰۱۲۳۴۵۶۷۸۹';
  final s = value?.toString() ?? '';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final i = en.indexOf(ch);
    b.write(i >= 0 ? fa[i] : ch);
  }
  return b.toString();
}
