abstract final class CommonCopy {
  static const km = 'km';
  static const min = 'min';
  static const kcal = 'kcal';
  static const bpm = 'bpm';
  static const perKm = '/km';
  static const kmPerHour = 'km/h';

  // ⚠ awaiting design sign-off — imperial words appear in no sheet yet (Flow 6 Units).
  static const mi = 'mi';
  static const perMi = '/mi';
  static const mph = 'mph';

  static const today = 'today';
  static const yesterday = 'yesterday';
  static const close = 'Close';

  // TODO(l10n): English-only until localization lands; intl is not a dependency.
  static const weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
}
