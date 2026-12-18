/// Shared disclosure strings for Settings and privacy policy alignment (BL-32).
library;

const String kAnonymousAnalyticsTitle = 'Anonymous analytics';

const String kAnonymousAnalyticsSubtitle =
    'Helps us understand app usage and stability. No ads or personal data.';

const String kAnonymousAnalyticsDisabledEffect =
    'When off, anonymous usage analytics and crash diagnostics are not sent to Firebase.';

const String kPrivacyPolicyLinkLabel = 'Privacy policy';

const String kPrivacyPolicyScreenTitle = 'Privacy Policy';

const String kDailyReminderDisclosure =
    'The daily reminder is optional and off by default. When you turn it on, '
    'your device is asked for notification permission and shows one local '
    'notification a day. Nothing is sent to us.';

const String kPrivacyPolicySummary =
    'miToosa is local-first. Game progress stays on your device. '
    'When enabled, anonymous usage analytics and crash diagnostics may be sent '
    'to Firebase (Analytics and Crashlytics). We do not use ad targeting or collect your name, '
    'email, or account credentials. You can turn analytics off anytime in Settings. '
    '$kDailyReminderDisclosure';
