const bool kDemoAuth = bool.fromEnvironment(
  'PARTNER_DEMO_AUTH',
  defaultValue: false,
);
const bool kLiveAuth = bool.fromEnvironment(
  'PARTNER_LIVE_AUTH',
  defaultValue: true,
);
const bool kDemoSubmitToDashboard = bool.fromEnvironment(
  'PARTNER_DEMO_SUBMIT',
  defaultValue: false,
);
const bool kDemoSkipVerificationValidation = bool.fromEnvironment(
  'PARTNER_DEMO_SKIP_VERIFICATION',
  defaultValue: false,
);

const bool kDemoRiderAutoAssign = false;
const Duration kDemoRiderAssignDelay = Duration(seconds: 5);
