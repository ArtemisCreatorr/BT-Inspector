/// Where a manufacturer name comes from.
enum ManufacturerSource {
  /// Manufacturer Name String of the Device Information Service.
  device,

  /// Guessed from the advertised device name.
  name,
}

class ManufacturerInfo {
  const ManufacturerInfo(this.name, this.source);

  final String name;
  final ManufacturerSource source;

  @override
  bool operator ==(Object other) =>
      other is ManufacturerInfo && other.name == name && other.source == source;

  @override
  int get hashCode => Object.hash(name, source);

  @override
  String toString() => 'ManufacturerInfo($name, $source)';
}

/// Determines the manufacturer of a device.
///
/// Android does not report the manufacturer of classic devices, so the value the device reports
/// itself (BLE Device Information Service) is preferred and the device name is the fallback.
class ManufacturerResolver {
  const ManufacturerResolver();

  /// Ordered: the first matching pattern wins ("Xbox Wireless Controller" before Sony's
  /// "Wireless Controller").
  static final List<(RegExp, String)> _patterns = [
    (_re(r'xbox|microsoft|surface'), 'Microsoft'),
    (
      _re(
        r'xiaomi|redmi|\bmi\s?(smart\s)?band\b|\bmi\s?watch\b|\bpoco\b|\bmijia\b',
      ),
      'Xiaomi',
    ),
    (_re(r'^kz([\s_-]|$)|\bkz[\s_-]?(az|xz|ze|zs|zsn|zst|edx)'), 'KZ'),
    (_re(r'airpods|iphone|ipad|macbook|apple|beats'), 'Apple'),
    (_re(r'samsung|galaxy'), 'Samsung'),
    (_re(r'^w[hfi]-|sony|dualsense|dualshock|^wireless controller$'), 'Sony'),
    (_re(r'huawei|freebuds|honor'), 'Huawei'),
    (_re(r'\bjbl\b'), 'JBL'),
    (_re(r'\bbose\b'), 'Bose'),
    (_re(r'sennheiser|momentum'), 'Sennheiser'),
    (_re(r'oneplus'), 'OnePlus'),
    (_re(r'pixel buds|google'), 'Google'),
    (_re(r'logitech|\bmx (master|keys|anywhere)'), 'Logitech'),
    (_re(r'soundcore|anker'), 'Anker'),
    (_re(r'garmin|forerunner|fenix'), 'Garmin'),
    (_re(r'fitbit'), 'Fitbit'),
    (_re(r'amazfit|huami|zepp'), 'Zepp Health'),
    (_re(r'nothing ear|^ear \(\d'), 'Nothing'),
  ];

  static RegExp _re(String pattern) => RegExp(pattern, caseSensitive: false);

  ManufacturerInfo? resolve({String? reported, String? name}) {
    final fromDevice = reported?.trim();
    if (fromDevice != null && fromDevice.isNotEmpty) {
      return ManufacturerInfo(
        _canonical(fromDevice) ?? fromDevice,
        ManufacturerSource.device,
      );
    }
    final deviceName = name?.trim();
    if (deviceName != null && deviceName.isNotEmpty) {
      final canonical = _canonical(deviceName);
      if (canonical != null) {
        return ManufacturerInfo(canonical, ManufacturerSource.name);
      }
    }
    return null;
  }

  String? _canonical(String text) {
    for (final (pattern, manufacturer) in _patterns) {
      if (pattern.hasMatch(text)) return manufacturer;
    }
    return null;
  }
}
