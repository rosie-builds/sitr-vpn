/// Two-language strings. Arabic is the default; English is one tap away in settings.
class S {
  const S(this.ar);

  final bool ar;

  String _t(String arText, String enText) => ar ? arText : enText;

  String get appName => _t('سِتر', 'Sitr');
  String get tagline => _t('خصوصيتك، محفوظة', 'Your privacy, kept');

  String get tabHome => _t('الرئيسية', 'Home');
  String get tabServers => _t('السيرفرات', 'Servers');
  String get tabSettings => _t('الإعدادات', 'Settings');

  String get statusIdle => _t('غير متصل', 'Not connected');
  String get statusConnecting => _t('جاري الاتصال…', 'Connecting…');
  String get statusConnected => _t('متصل ومحمي', 'Connected');
  String get statusDisconnecting => _t('جاري الفصل…', 'Disconnecting…');
  String get statusError => _t('الاتصال فشل', 'Connection failed');

  String get tapToConnect => _t('اضغط للاتصال', 'Tap to connect');
  String get tapToDisconnect => _t('اضغط للفصل', 'Tap to disconnect');
  String get connect => _t('اتصال', 'Connect');
  String get disconnect => _t('فصل', 'Disconnect');
  String get retry => _t('حاول تاني', 'Try again');

  String get download => _t('تنزيل', 'Download');
  String get upload => _t('رفع', 'Upload');
  String get session => _t('المدة', 'Session');
  String get speed => _t('السرعة', 'Speed');

  String get server => _t('السيرفر', 'Server');
  String get changeServer => _t('تغيير', 'Change');
  String get noServer => _t('مفيش سيرفر مختار', 'No server selected');
  String get serversSub => _t('اختار الأقرب ليك', 'Pick the closest one');
  String get addServer => _t('إضافة سيرفر', 'Add server');
  String get ping => _t('الاستجابة', 'Ping');
  String get ms => _t('مللي', 'ms');
  String get active => _t('الحالي', 'Active');
  String get deleteServer => _t('حذف', 'Delete');
  String get deleted => _t('اتحذف', 'Deleted');
  String get searchServers => _t('دوّر على سيرفر', 'Search servers');

  String get emptyServersTitle => _t('لسه مفيش سيرفرات', 'No servers yet');
  String get emptyServersBody => _t(
    'جهّز سيرفرك من حزمة السيرفر اللي معاك، وبعد كده استورد ملف .conf هنا.',
    'Set up your server with the kit you have, then import its .conf file here.',
  );

  String get importTitle => _t('استيراد إعداد', 'Import a config');
  String get importSub => _t(
    'من ملف WireGuard أو باللصق',
    'From a WireGuard file or by pasting it',
  );
  String get importHint => _t(
    '[Interface]\nPrivateKey = …\nAddress = 10.8.0.2/32\nDNS = 1.1.1.1\n\n[Peer]\nPublicKey = …\nEndpoint = vps.example.com:51820\nAllowedIPs = 0.0.0.0/0',
    '[Interface]\nPrivateKey = …\nAddress = 10.8.0.2/32\nDNS = 1.1.1.1\n\n[Peer]\nPublicKey = …\nEndpoint = vps.example.com:51820\nAllowedIPs = 0.0.0.0/0',
  );
  String get fromFile => _t('من ملف', 'From file');
  String get paste => _t('لصق', 'Paste');
  String get saveServer => _t('حفظ السيرفر', 'Save server');
  String get serverName => _t('اسم السيرفر', 'Server name');
  String get serverNameHint => _t('مثال: فرانكفورت', 'e.g. Frankfurt');
  String get errNoSections => _t('الملف مش إعداد WireGuard صالح', 'This is not a valid WireGuard config');
  String get errNoKeys => _t('ناقص PrivateKey أو PublicKey', 'PrivateKey or PublicKey is missing');
  String get errNoEndpoint => _t('ناقص Endpoint', 'Endpoint is missing');
  String get errBadKey => _t('المفتاح مش صالح (لازم 44 حرف base64)', 'A key is invalid (44 base64 characters)');
  String get imported => _t('السيرفر اتضاف', 'Server added');
  String get copied => _t('اتنسخ', 'Copied');
  String get copy => _t('نسخ', 'Copy');
  String get qrTitle => _t('كود QR', 'QR code');
  String get qrHint => _t(
    'امسحه من تطبيق WireGuard على جهاز تاني',
    'Scan it from WireGuard on another device',
  );

  String get settingsLang => _t('اللغة', 'Language');
  String get arabic => 'العربية';
  String get english => 'English';
  String get settingsAuto => _t('اتصال تلقائي عند الفتح', 'Auto-connect on launch');
  String get settingsKill => _t('قفل الشبكة', 'Kill switch');
  String get settingsKillBody => _t(
    'أندرويد بيدعمه من إعدادات النظام: الإعدادات ← الشبكة ← VPN ← سِتر ← الاتصال الدائم. ساعتها لو الـ VPN وقع، النت بيقف بدل ما يعدي من غير حماية.',
    'Android handles this in system settings: Settings → Network → VPN → Sitr → Always-on VPN. If the tunnel drops, traffic stops instead of going out unprotected.',
  );
  String get settingsEngine => _t('محرك النفق', 'Tunnel engine');
  String get about => _t('عن التطبيق', 'About');
  String get aboutBody => _t(
    'سِتر عميل WireGuard بسيط: التشفير كله جوه نفق WireGuard، والتطبيق مش بيسجّل ولا بيقرا أي حاجة من ترافيكك.',
    'Sitr is a thin WireGuard client: encryption happens inside the WireGuard tunnel, and the app does not log or inspect any of your traffic.',
  );
  String get version => _t('الإصدار', 'Version');
  String get platformOnly => _t('الاتصال شغال على أندرويد بس', 'Connecting works on Android only');
  String get previewNotice => _t('معاينة واجهة', 'UI preview');

  String get connectingTo => _t('بيتصل بـ', 'Connecting to');
  String get connectedTo => _t('متصل بـ', 'Connected to');
  String get unknownError => _t('حصل خطأ غير متوقع', 'Something went wrong');
}
