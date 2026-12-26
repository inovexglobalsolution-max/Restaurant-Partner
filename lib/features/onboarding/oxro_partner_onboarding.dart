import 'oxro_location_picker.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../../app/config/demo_config.dart';
import '../../app/router/oxro_page_route.dart';
import '../../app/session/session_service.dart';
import '../auth/data/auth_repository.dart';
import '../auth/data/mock_auth_repository.dart';
import '../auth/data/real_auth_repository.dart';
import '../dashboard/presentation/screens/home_dashboard_screen.dart';
import '../verification/data/verification_models.dart';
import '../verification/data/verification_repository.dart';
import '../verification/data/api_verification_repository.dart';
import '../verification/presentation/screens/documentation_status_screen.dart';
import '../verification/presentation/widgets/document_upload_tile.dart';

const _navy = Color(0xFF06163D);
const _loginNavy = Color(0xFF050F28);
const _pageGradient = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0D2148), Color(0xFF081A3C), Color(0xFF050F28)]);
const _ctaGradient = [Color(0xFFFF8738), Color(0xFFFF6A00), Color(0xFFE85D00)];
const _ink = Color(0xFF071230);
const _orange = Color(0xFFC2410C);
const _brown = Color(0xFF994700);
const _field = Color(0xFFF3F2FF);
const _line = Color(0xFFC4C5DA);
const _muted = Color(0xFF434657);
const _asset = 'assets/onboarding/';

const _partnerTerms = <List<String>>[
  ["1. Restaurant Registration", "• Restaurant partners must provide accurate and complete registration details.\n\n• Restaurants must have valid business registration and applicable food licenses.\n\n• Login credentials must be kept confidential.\n\n• Only authorized restaurant representatives can manage the account.\n\n• The platform reserves the right to approve or reject registration applications."],
  ["2. KYC and Document Verification", "Restaurant partners must submit the following documents for verification:\n\n• FSSAI License or Registration Certificate.\n\n• PAN Card (business or proprietor).\n\n• GST Registration Certificate, if applicable.\n\n• Bank account details and cancelled cheque or bank proof.\n\n• Owner's or authorized representative's identification.\n\n• Restaurant address proof.\n\n• Other documents requested by the platform.\n\nThe platform may suspend or reject accounts if submitted documents are incorrect, expired, or fraudulent."],
  ["3. Menu and Pricing", "• Restaurant partners are responsible for maintaining accurate menu information.\n\n• Food descriptions, prices, images, and availability must be updated regularly.\n\n• Prices displayed on the platform must be accurate.\n\n• Any changes in menu prices must be updated through the partner dashboard.\n\n• Restaurants must not list prohibited or illegal food products."],
  ["4. Order Management", "• Restaurant partners must accept or reject incoming orders within the specified time.\n\n• Accepted orders must be prepared according to the customer's requirements.\n\n• Restaurants must ensure food quality, quantity, and packaging.\n\n• Orders must be prepared within the estimated preparation time.\n\n• Restaurants must immediately notify the platform about unavailable items."],
  ["5. Food Quality and Hygiene", "• Restaurants must follow applicable food safety and hygiene regulations.\n\n• Food must be fresh, safe, and suitable for consumption.\n\n• Proper packaging must be used to prevent leakage or contamination.\n\n• Restaurants are responsible for food quality and preparation standards.\n\n• Any food safety complaints must be addressed promptly."],
  ["6. Commission and Platform Charges", "• The platform may charge a commission on every successful order.\n\n• Applicable commission percentages and additional charges will be communicated during onboarding.\n\n• Taxes and other applicable charges will be calculated according to relevant laws.\n\n• The platform reserves the right to revise commission rates with prior notice."],
  ["7. Payments and Settlements", "• Payments will be transferred to the registered bank account.\n\n• Settlement frequency and timelines will be communicated to the restaurant partner.\n\n• Applicable commissions, refunds, adjustments, and other agreed charges may be deducted before settlement.\n\n• Restaurants must provide accurate bank details.\n\n• The platform is not responsible for payment delays caused by incorrect bank information or banking issues."],
  ["8. Order Cancellation and Refunds", "• Restaurants must promptly inform the platform if they cannot fulfil an order.\n\n• Repeated restaurant-side cancellations may result in penalties or account restrictions, as permitted by the agreed policies and applicable law.\n\n• Refunds will be processed according to the platform's refund policy.\n\n• Restaurants may be held responsible for refunds arising from incorrect, missing, damaged, or poor-quality items, subject to investigation."],
  ["9. Delivery and Packaging", "• Restaurants must pack orders securely and hygienically.\n\n• Orders must be handed over to the assigned delivery partner within the agreed timeframe.\n\n• Restaurants must verify the order before handover.\n\n• Restaurants are responsible for delays caused by their food preparation or packaging."],
  ["10. Customer Complaints and Disputes", "• Restaurant partners must cooperate in resolving customer complaints.\n\n• The platform may investigate complaints related to food quality, incorrect orders, missing items, or delays.\n\n• Appropriate corrective action may be taken based on the investigation."],
  ["11. Account Suspension and Termination", "The platform reserves the right to temporarily suspend or permanently terminate a restaurant account in cases involving:\n\n• Repeated order cancellations.\n\n• Fraudulent activities or false information.\n\n• Poor food quality or hygiene violations.\n\n• Customer harassment or misconduct.\n\n• Violation of platform policies.\n\n• Expired or invalid licenses.\n\n• Unresolved payment or contractual disputes.\n\nWhere appropriate, the restaurant partner will receive prior notice and an opportunity to respond."],
  ["12. Data Privacy and Confidentiality", "• Restaurant partners must protect customer information.\n\n• Customer details must only be used to fulfil orders.\n\n• Sharing or misusing customer information is strictly prohibited.\n\n• Both parties must follow applicable data protection and privacy laws."],
  ["13. Platform Responsibilities", "The platform will:\n\n• Provide access to the restaurant partner dashboard.\n\n• Display restaurant menus and available products.\n\n• Provide order management functionality.\n\n• Share relevant order and settlement information.\n\n• Provide support for platform-related technical issues.\n\nThe platform does not guarantee a minimum number of orders, revenue, or business growth."],
  ["14. Changes to Terms and Conditions", "The platform may update these Terms and Conditions from time to time. Restaurant partners will be notified of significant changes. Continued use of the platform after the effective date of changes constitutes acceptance, where legally permitted."],
  ["15. Governing Law and Jurisdiction", "These Terms and Conditions shall be governed by the applicable laws of India. Any disputes shall be handled by the competent courts having jurisdiction, subject to applicable law."],
  ["16. Restricted & Prohibited Food Items Policy", "Restaurant partners must strictly follow all applicable Indian food safety laws, FSSAI regulations, state government regulations and the platform's food listing policies. The platform does not allow restaurants to list, advertise, sell or deliver prohibited, illegal, unsafe or restricted food products.\n\n16.1 Prohibited and Restricted Food Items\n\nA. Tobacco and Chewing Products\n\n• Areca nut (betel nut / supari), including packaged and processed products, as per platform policy.\n\n• Gutka and tobacco-containing pan masala.\n\n• Chewing tobacco, khaini, zarda and similar products.\n\n• Nicotine-containing consumable products.\n\n• Any tobacco or nicotine products prohibited by applicable law.\n\nB. Illegal and Prohibited Substances\n\n• Cannabis, marijuana, THC and other prohibited narcotic or psychotropic substances.\n\n• Food products containing unauthorized or prohibited medicinal substances.\n\n• Products containing banned or unauthorized ingredients.\n\nC. Unsafe Food Products\n\n• Expired, spoiled or contaminated food.\n\n• Adulterated or counterfeit food products.\n\n• Food containing prohibited additives, colours or preservatives.\n\n• Food prepared or stored in unhygienic conditions.\n\n• Food products from unauthorized or illegal sources.\n\nD. Alcohol and Restricted Consumables\n\n• Alcoholic beverages, unless specifically permitted by the platform and legally authorized.\n\n• Products containing prohibited intoxicating substances.\n\n• Prescription medicines and pharmaceutical products sold as food.\n\n• Restricted or unauthorized dietary supplements.\n\nE. Other Restricted Food Items\n\n• Meat, seafood or animal products obtained from illegal or unauthorized sources.\n\n• Food products prohibited by FSSAI or applicable state regulations.\n\n• Any other item restricted by the platform's internal food safety and listing policy."],
  ["17. Mandatory Compliance", "• Restaurant partners must ensure that every listed food item complies with applicable laws.\n\n• All ingredients must be accurately disclosed.\n\n• Restaurants must provide valid licenses and supporting documents when requested.\n\n• Restaurants must not sell prohibited products separately or include them as complimentary items with food orders.\n\n• The platform reserves the right to reject or remove any food listing that violates this policy."],
  ["18. Violation and Account Suspension", "If a restaurant partner violates this policy, the platform reserves the right to:\n\n• Immediately remove the prohibited food listing.\n\n• Suspend the restaurant account temporarily.\n\n• Permanently terminate the restaurant partnership for serious or repeated violations.\n\n• Withhold disputed payments only where legally permitted and contractually agreed.\n\n• Report violations to the relevant authorities where required by law."],
  ["19. Partner Declaration", "By registering on the platform, restaurant partners confirm that they will not list, sell, advertise or deliver any prohibited or restricted food products. They agree to comply with the platform's Restricted Food Items Policy and all applicable food safety regulations.\n\nThe platform reserves the right to update this policy whenever necessary to maintain food safety, legal compliance and customer protection."],
  ["20. Acceptance and Agreement", "By registering as a restaurant partner and accepting these Terms and Conditions, you confirm that:\n\n• You have read and understood all the terms.\n\n• All submitted business information and documents are accurate.\n\n• You agree to comply with platform policies.\n\n• You accept the applicable commission and settlement terms.\n\n• You agree to maintain food safety and service standards."],
];

enum PartnerScreen {welcome, login, createAccount, verifyEmail, service, business, location, hours, legal, bank, terms, review, complete}

/// Native HTML-converted onboarding, used by the existing application routes.
class OxroPartnerOnboarding extends StatefulWidget {
  const OxroPartnerOnboarding({super.key, this.initialScreen = PartnerScreen.welcome,
    this.repository, this.verificationRepository = const ApiVerificationRepository(),
    this.picker, this.initialEmail, this.initialName, this.initialLoginOtp = false});
  final PartnerScreen initialScreen;
  final AuthRepository? repository;
  final VerificationRepository verificationRepository;
  final DocumentPicker? picker;
  final String? initialEmail, initialName;
  final bool initialLoginOtp;
  @override State<OxroPartnerOnboarding> createState() => _OxroPartnerOnboardingState();
}

class _OxroPartnerOnboardingState extends State<OxroPartnerOnboarding> with SingleTickerProviderStateMixin {
  late PartnerScreen screen;
  late final AuthRepository _auth;
  late bool _loginOtp;
  VerificationDraft _draft = VerificationDraft();
  VerificationSubmission? _submission;
  final Map<String, VerificationDocument?> _documents = {};
  Timer? _resendTimer;
  int _resendIn = 0;
  bool _restoring = false;
  static const _serviceTypes = ['both','delivery_only','dining_only'];
  int slide = 0, service = 0, radius = 5, prep = 20, preference = 0, settlement = 0;
  bool remember = true, hide = true, alerts = true, noGst = false, confirm = false, busy = false;
  static const _restaurantCategories = <String>[
    'Restaurant / Casual Dining', 'Cloud Kitchen',
    'Quick Service (QSR) / Fast Food', 'Cafe, Bakery & Desserts',
    'Sweets, Snacks & Beverages', 'Food Truck / Kiosk',
  ];
  static const _categoryKeys = ['restaurant','cloud','qsr','bakery','sweets','truck'];
  static const _legacyCategories = <String,String>{
    'Dine-in + Delivery Restaurant': 'Restaurant / Casual Dining',
    'Cloud Kitchen (Delivery Only)': 'Cloud Kitchen',
    'Bakery, Cafe & Desserts': 'Cafe, Bakery & Desserts',
    'Quick Service / Takeaway': 'Quick Service (QSR) / Fast Food',
  };
  String outlet = 'Restaurant / Casual Dining', packaging = 'Free Packaging (₹0)';
  bool get _isSweets => outlet == _restaurantCategories[4];
  bool get _isBakery => outlet == _restaurantCategories[3];
  List<String> get _dietLabels => _isSweets ? const <String>[] : _isBakery
      ? const ['Pure Veg / Eggless', 'Veg & Contains Egg']
      : const ['Veg & Non-Veg', 'Pure Veg', 'Non-Veg Only'];
  List<String> get _dietKeys => _isSweets ? const <String>[] : _isBakery
      ? const ['eggless','contains_egg'] : const ['both','veg','nonveg'];
  String feedback = '';
  final _form = GlobalKey<FormState>();
  final _controllers = <String, TextEditingController>{};
  final _uploads = <String,String>{};
  final _enabled = List<bool>.filled(7,true);
  final _opens = List<TimeOfDay>.generate(7,(i)=>TimeOfDay(hour:i==6?10:9,minute:0));
  final _closes = List<TimeOfDay>.generate(7,(i)=>TimeOfDay(hour:23,minute:i>=4?30:0));
  late final AnimationController _float;
  final _slideTitles = ['Manage Orders Effortlessly','Seamless Rider Handoff','Grow Your Business'];
  final _slideBodies = ['Accept incoming kitchen tickets in one tap with live prep timers and smart alerts.','Coordinate smooth pickups with OXRO riders and track every order to the doorstep.','Monitor daily revenue, top-selling dishes, and fast bank payouts from one dashboard.'];
  final _slideImages = ['01_manage_orders.png','02_rider_handoff.png','03_grow_your_business.png'];
  final _slideIcons = [Icons.soup_kitchen_outlined,Icons.two_wheeler,Icons.trending_up];
  final _days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
  TextEditingController c(String key) => _controllers.putIfAbsent(key,()=>TextEditingController());
  String val(String key) => c(key).text.trim();
  @override void initState(){
    super.initState();
    screen=widget.initialScreen;
    _loginOtp=widget.initialLoginOtp;
    _auth=widget.repository ?? ((kDemoAuth && !kLiveAuth) ? const MockAuthRepository() : const RealAuthRepository());
    _float=AnimationController(vsync:this,duration:const Duration(seconds:5));
    if(screen==PartnerScreen.welcome||screen==PartnerScreen.complete)_float.repeat();
    if(widget.initialEmail!=null){c('email').text=widget.initialEmail!;c('loginEmail').text=widget.initialEmail!;}
    if(widget.initialName!=null)c('owner').text=widget.initialName!;
    unawaited(_restoreLoginEmail());
    if(screen==PartnerScreen.verifyEmail)_startResend();
    if(screen.index>=PartnerScreen.service.index){_restoring=true;unawaited(_restore());}
  }
  @override void dispose(){_resendTimer?.cancel();_float.dispose();for(final x in _controllers.values){x.dispose();}super.dispose();}
  void go(PartnerScreen s){if(!mounted)return;FocusScope.of(context).unfocus();if(screen==PartnerScreen.login&&s!=PartnerScreen.login){_controllers['loginPassword']?.clear();hide=true;}if(s==PartnerScreen.welcome||s==PartnerScreen.complete){_float.repeat();}else{_float.stop();}if(s!=PartnerScreen.verifyEmail)_resendTimer?.cancel();setState((){screen=s;feedback='';});}
  void msg(String s){if(mounted)setState(()=>feedback=s);}
  void back(){if(busy)return;if(screen==widget.initialScreen&&Navigator.canPop(context)){Navigator.pop(context);return;}switch(screen){
    case PartnerScreen.welcome:if(Navigator.canPop(context))Navigator.pop(context);return;
    case PartnerScreen.login:go(PartnerScreen.welcome);return;
    case PartnerScreen.createAccount:if(val('loginEmail').isEmpty)c('loginEmail').text=val('email');go(PartnerScreen.login);return;
    case PartnerScreen.verifyEmail:go(_loginOtp?PartnerScreen.login:PartnerScreen.createAccount);return;
    case PartnerScreen.service:go(PartnerScreen.login);return;
    case PartnerScreen.review:if(_demoSetupNavigation)go(PartnerScreen.terms);return;
    case PartnerScreen.complete:if(_demoSetupNavigation)go(PartnerScreen.review);return;
    default:go(PartnerScreen.values[screen.index-1]);
  }}
  Future<void> task(Future<void> Function() action) async {if(busy)return;setState((){busy=true;feedback='';});try{await action();}on AuthException catch(e){msg(e.message);}catch(e){msg('Unable to complete the action. Please try again.');}finally{if(mounted)setState(()=>busy=false);}}
  // Local UI preview: bypass mandatory inputs only with the mock auth repository.
  bool get _demoAuthNavigation => kDemoAuth && _auth is MockAuthRepository;
  bool get _demoSetupNavigation => _demoAuthNavigation &&
      kDemoSkipVerificationValidation &&
      widget.verificationRepository is LocalVerificationRepository;
  bool validate()=>_form.currentState?.validate()??true;
  String get _demoOtp => RegExp(r'^\d{6}$').hasMatch(val('otp')) ? val('otp') : '000000';
  void _startResend(){_resendTimer?.cancel();_resendIn=30;_resendTimer=Timer.periodic(const Duration(seconds:1),(t){if(!mounted){t.cancel();return;}setState(()=>_resendIn=math.max(0,_resendIn-1));if(_resendIn==0)t.cancel();});}
  Future<void> _register() => _auth.register(name:val('owner'),email:val('email'),restaurantName:val('restaurant'),phone:val('phone'),city:val('city'));
  Future<void> sendCode() async {if(!_demoAuthNavigation&&!validate())return;await task(()async{await _register();if(!mounted)return;_loginOtp=false;c('otp').clear();_startResend();go(PartnerScreen.verifyEmail);});}
  // Remember the email only; never store or send the password to the OTP API.
  static const _rememberEmailKey = 'oxro_partner_remembered_email';
  static const _rememberChoiceKey = 'oxro_partner_remember_login';
  Future<void> _restoreLoginEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final stored = prefs.getString(_rememberEmailKey);
      final choice = prefs.getBool(_rememberChoiceKey) ?? true;
      setState(() {
        remember = choice;
        if (choice && widget.initialEmail == null && c('loginEmail').text.isEmpty && stored != null) {
          c('loginEmail').text = stored;
        }
      });
    } catch (_) { /* Remembering the email is optional. */ }
  }
  Future<void> _saveLoginEmail(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_rememberChoiceKey, remember);
      if (remember && email.isNotEmpty) {
        await prefs.setString(_rememberEmailKey, email);
      } else {
        await prefs.remove(_rememberEmailKey);
      }
    } catch (_) { /* Login can proceed without local preferences. */ }
  }
  Future<void> signIn() async {
    if (busy) return;
    if (_demoAuthNavigation) {
      // UI preview only. Blank fields are permitted as requested. This uses
      // the existing mock session, never the real authentication API.
      await task(() async {
        final enteredEmail = val('loginEmail');
        final email = enteredEmail.isEmpty ? 'owner@restobite.in' : enteredEmail;
        await _saveLoginEmail(enteredEmail);
        final session = await _auth.verifyLoginOtp(email: email, otp: '000000');
        if (!mounted) return;
        c('loginPassword').clear();
        c('email').text = email;
        await SessionService.saveSession(token: session.token, partner: session.partner);
        await _afterLogin();
      });
      return;
    }
    if (!validate()) return;
    await _offerEmailCode();
  }
  Future<void> _offerEmailCode({bool forgot = false}) async {
    if (busy) return;
    final email = val('loginEmail');
    final error = emailCheck(email);
    if (error != null) { msg(error); return; }
    if (!forgot) {
      if (_demoAuthNavigation) { msg('Password sign-in is preview-only in demo. Use email code.'); return; }
      final proceed = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
        title: const Text('Use email code to sign in'),
        content: const Text("Password sign-in is not enabled on this server. We'll send a secure 6-digit code to your email."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Send code')),
        ],
      ));
      if (!mounted || proceed != true) return;
    }
    await task(() async {
      if (forgot) {
        await _auth.requestPasswordReset(email: email);
      } else {
        await _auth.sendLoginOtp(email: email);
      }
      await _saveLoginEmail(email);
      if (!mounted) return;
      c('loginPassword').clear();
      _loginOtp = true;
      go(PartnerScreen.verifyEmail);
      if (forgot && mounted) msg('Reset code sent. Enter the code to sign in.');
    });
  }

  Future<void> google() async {
    await task(() async {
      try {
        final session = await _auth.signInWithGoogle();
        await SessionService.saveSession(token: session.token, partner: session.partner);
        await _afterLogin();
      } on GoogleSignupRequiredException catch (e) {
        if (!mounted) return;
        c('email').text = e.email;
        c('owner').text = e.name ?? '';
        go(PartnerScreen.createAccount);
      }
    });
  }

  Future<void> resend() async {
    if (_resendIn > 0 || busy) return;
    await task(() async {
      final email = _loginOtp ? val('loginEmail') : val('email');
      if (_loginOtp) {
        await _auth.sendLoginOtp(email: email);
      } else {
        await _register();
      }
      if (!mounted) return;
      c('otp').clear();
      _startResend();
      msg('Verification code sent.');
    });
  }

  Future<void> verify() async {
    if (_demoAuthNavigation) {
      final email = _loginOtp ? (val('loginEmail').isEmpty ? 'owner@restobite.in' : val('loginEmail')) : (val('email').isEmpty ? 'owner@restobite.in' : val('email'));
      await task(() async {
        if (_loginOtp) {
          final session = await _auth.verifyLoginOtp(email: email, otp: _demoOtp);
          await SessionService.saveSession(token: session.token, partner: session.partner);
          await _afterLogin();
        } else {
          await _auth.verifySignupOtp(email: email, otp: _demoOtp);
          if (!mounted) return;
          go(PartnerScreen.login);
        }
      });
      return;
    }
    if (!validate()) return;
    await task(() async {
      final otp = val('otp');
      if (_loginOtp) {
        final session = await _auth.verifyLoginOtp(email: val('loginEmail'), otp: otp);
        await SessionService.saveSession(token: session.token, partner: session.partner);
        await _afterLogin();
      } else {
        await _auth.verifySignupOtp(email: val('email'), otp: otp);
        if (!mounted) return;
        go(PartnerScreen.login);
      }
    });
  }

  Future<void> _afterLogin() async {final type=await SessionService.serviceType();final submission=await widget.verificationRepository.submission();if(!mounted)return;if(type==null){go(PartnerScreen.service);await _restore();}else if(submission?.status==VerificationStatus.approved){_submission=submission;_draft=submission!.draft;go(PartnerScreen.complete);await _restore();}else if(submission?.status==VerificationStatus.pending){_submission=submission;_draft=submission!.draft;go(PartnerScreen.review);await _restore();}else if(submission!=null){replaceAllWith(context,DocumentationStatusScreen(submission:submission));}else{service=math.max(0,_serviceTypes.indexOf(type));go(PartnerScreen.business);await _restore();}}
  Future<void> chooseService() async {await task(()async{await SessionService.saveServiceType(_serviceTypes[service]);go(PartnerScreen.business);await _restore();});}
  Future<void> _restore() async {try{final saved=await widget.verificationRepository.loadDraft();final previous=saved==null?await widget.verificationRepository.submission():null;final partner=await SessionService.partner();final type=await SessionService.serviceType();if(!mounted)return;_draft=saved??previous?.draft??_draft;if(previous!=null)_submission=previous;_documents.addAll(_draft.documents);if(type!=null)service=math.max(0,_serviceTypes.indexOf(type));void fill(String k,String? v){if(val(k).isEmpty&&v!=null)c(k).text=v;}
    fill('restaurant',_draft.restaurantName.isNotEmpty?_draft.restaurantName:partner?['restaurantName']?.toString());fill('owner',_draft.ownerName.isNotEmpty?_draft.ownerName:partner?['name']?.toString());fill('email',_draft.email.isNotEmpty?_draft.email:partner?['email']?.toString());fill('phone',_draft.contact.isNotEmpty?_draft.contact:partner?['phone']?.toString());fill('city',_draft.city.isNotEmpty?_draft.city:partner?['city']?.toString());fill('street',_draft.addrLine);fill('shop',_draft.building);fill('pin',_draft.addrPin);fill('fssai',_draft.fssaiNumber);fill('pan',_draft.panNumber);fill('gst',_draft.gstNumber);fill('holder',_draft.bankHolder);fill('account',_draft.accountNumber);fill('ifsc',_draft.bankIfsc);fill('since',_draft.operatingSince);fill('legalName',_draft.legalName);fill('bankName',_draft.bankName);fill('accountConfirm',_draft.accountConfirm);fill('bankBranch',_draft.bankBranch);fill('district',_draft.district);fill('area',_draft.area);
    for(final e in _documents.entries){if(e.value!=null)_uploads[e.key]=e.value!.fileName;}
    final extra=_draft.setupDetails;if(saved!=null&&screen==PartnerScreen.business){final resume=PartnerScreen.values.where((x)=>x.name==(extra['resumeScreen']=='menu'?'terms':extra['resumeScreen'])&&x.index>=PartnerScreen.business.index&&x.index<=PartnerScreen.terms.index);if(resume.isNotEmpty)screen=resume.first;}for(final k in ['expiry']){fill(k,extra[k]?.toString());}
    if(extra['radiusKm'] is int && [3,5,8,10].contains(extra['radiusKm']))radius=extra['radiusKm'] as int;
    if(extra['prepMinutes'] is int && [15,20,30,45].contains(extra['prepMinutes']))prep=extra['prepMinutes'] as int;
    if(extra['settlementCycle'] is int)settlement=(extra['settlementCycle'] as int).clamp(0,1).toInt();
    if(extra['whatsappAlerts'] is bool)alerts=extra['whatsappAlerts'] as bool;if(extra['gstExempt'] is bool)noGst=extra['gstExempt'] as bool;
    final categoryIndex=_categoryKeys.indexOf(extra['restaurantCategory']?.toString()??'');
    final previousOutlet=extra['outlet']?.toString()??'';
    final restoredOutlet=_legacyCategories[previousOutlet]??previousOutlet;
    if(categoryIndex>=0){outlet=_restaurantCategories[categoryIndex];}
    else if(_restaurantCategories.contains(restoredOutlet)){outlet=restoredOutlet;}
    final storedDiet=_dietKeys.indexOf(extra['dietaryType']?.toString()??'');
    if(storedDiet>=0){preference=storedDiet;}
    else if(!_isSweets&&extra['foodPreference'] is int){
      final previousDiet=extra['foodPreference'] as int;
      // Earlier versions used index 2 for Halal; do not silently relabel it Non-Veg Only.
      preference=categoryIndex<0 ? (previousDiet==1&&!_isBakery?1:0) : previousDiet.clamp(0,_dietKeys.length-1).toInt();
    }else{preference=0;}
    if(['Free Packaging (₹0)','Flat ₹15 per order','Flat ₹25 per order'].contains(extra['packaging']))packaging=extra['packaging'] as String;
    final hours=extra['hours'];if(hours is List){for(int i=0;i<math.min(7,hours.length);i++){final h=hours[i];if(h is Map){_enabled[i]=h['open']==true;final a=h['startMinutes'];final b=h['endMinutes'];if(a is int&&a>=0&&a<1440)_opens[i]=TimeOfDay(hour:a~/60,minute:a%60);if(b is int&&b>=0&&b<1440)_closes[i]=TimeOfDay(hour:b~/60,minute:b%60);}}}
    const aliases={'FSSAI PDF':'fssai_cert','PAN':'pan_doc','Cancelled Cheque':'bank_proof','Kitchen':'kitchen_photo','Packing':'packing_photo','Facade':'restaurant_front','Owner Photo':'owner_photo','Identity Proof':'identity_doc','Registration Certificate':'registration_cert','Address Proof':'address_proof','GST Certificate':'gst_cert'};for(final e in aliases.entries){final d=_documents[e.value];if(d!=null)_uploads[e.key]=d.fileName;}
  }catch(_){msg('Could not restore saved setup.');}finally{if(mounted)setState(()=>_restoring=false);}}
  VerificationDraft _readDraft(){
    void save(String k,void Function(String) set){if(_controllers.containsKey(k))set(val(k));}
    save('restaurant',(v)=>_draft.restaurantName=v);save('owner',(v)=>_draft.ownerName=v);save('email',(v){_draft.email=v;_draft.ownerEmail=v;});save('phone',(v){_draft.contact=v;_draft.ownerMobile=v;});save('city',(v)=>_draft.city=v);save('street',(v)=>_draft.addrLine=v);save('shop',(v)=>_draft.building=v);save('pin',(v){_draft.addrPin=v;_draft.pincode=v;});save('fssai',(v)=>_draft.fssaiNumber=v);save('pan',(v)=>_draft.panNumber=v.toUpperCase());save('gst',(v)=>_draft.gstNumber=noGst?'':v.toUpperCase());save('holder',(v)=>_draft.bankHolder=v);save('account',(v)=>_draft.accountNumber=v);save('ifsc',(v)=>_draft.bankIfsc=v.toUpperCase());
    save('since',(v)=>_draft.operatingSince=v);save('legalName',(v)=>_draft.legalName=v);save('bankName',(v)=>_draft.bankName=v);save('accountConfirm',(v)=>_draft.accountConfirm=v);save('bankBranch',(v)=>_draft.bankBranch=v);save('district',(v)=>_draft.district=v);save('area',(v)=>_draft.area=v);_draft.ifsc=_draft.bankIfsc;
    _draft.restaurantAddress=[_draft.building,_draft.addrLine,_draft.city,_draft.addrPin].where((x)=>x.isNotEmpty).join(', ');
    _draft.documents.addAll(_documents);
    _draft.setupDetails.addAll({'termsAccepted':confirm,'service':_serviceTypes[service],'radiusKm':radius,'prepMinutes':prep,'outlet':outlet,'restaurantCategory':_categoryKeys[_restaurantCategories.indexOf(outlet)],'foodPreference':_isSweets?null:preference,'dietaryType':_isSweets?null:_dietKeys[preference],'whatsappAlerts':alerts,'packaging':packaging,'gstExempt':noGst,'settlementCycle':settlement,'expiry':val('expiry'),'hours':List.generate(7,(i)=>{'day':_days[i],'open':_enabled[i],'startMinutes':_opens[i].hour*60+_opens[i].minute,'endMinutes':_closes[i].hour*60+_closes[i].minute})});return _draft;
  }
  Future<void> nextSetup(PartnerScreen next,{bool check=true})async{if(check&&!_demoSetupNavigation&&!validate())return;await task(()async{final draft=_readDraft();draft.setupDetails['resumeScreen']=next.name;await widget.verificationRepository.saveDraft(draft);go(next);});}
  Future<void> upload(String kind) async {await task(()async{const keys={'FSSAI PDF':'fssai_cert','PAN':'pan_doc','Cancelled Cheque':'bank_proof','Kitchen':'kitchen_photo','Packing':'packing_photo','Facade':'restaurant_front','Owner Photo':'owner_photo','Identity Proof':'identity_doc','Registration Certificate':'registration_cert','Address Proof':'address_proof','GST Certificate':'gst_cert'};final key=keys[kind]??kind;final file=await (widget.picker??const SystemDocumentPicker()).pick(key:key,imagesOnly:['Kitchen','Packing','Facade','Owner Photo'].contains(kind));if(mounted&&file!=null){setState((){_uploads[kind]=file.fileName;_documents[key]=file;});await widget.verificationRepository.saveDraft(_readDraft());}});}
  Future<void> submit() async {if(!_demoSetupNavigation&&!confirm){msg('Please tick the agreement checkbox to continue.');return;}if(!_demoSetupNavigation){final required=['FSSAI PDF','PAN','Cancelled Cheque','Kitchen','Packing','Facade'];if(required.any((k)=>!_uploads.containsKey(k))){msg('Please attach all required documents and photos.');return;}if(!noGst&&(val('gst').length!=15||!_uploads.containsKey('GST Certificate'))){msg('Enter your GSTIN or select GST exemption.');return;}if(_draft.documents['owner_photo']==null||_draft.documents['identity_doc']==null||_draft.documents['registration_cert']==null||_draft.documents['address_proof']==null){msg('Existing verification policy requires owner identity, registration and address proofs. Return to Business, Location and Legal steps to upload them.');return;}}
    await task(()async{
      _submission=await widget.verificationRepository.submit(_readDraft());
      if(!mounted)return;
      go(PartnerScreen.review);
      final offline = ApiVerificationRepository.lastSubmitWasOffline;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(offline?'Saved locally; we will sync when online.':'KYC submitted for review.')));
    });}
  void dashboard(){if((_demoSetupNavigation && kDemoSubmitToDashboard)||_submission?.status==VerificationStatus.approved){replaceAllWith(context,const HomeDashboardScreen());}else if(_submission!=null){replaceAllWith(context,DocumentationStatusScreen(submission:_submission!));}else{msg('No verification submission found.');}}
  // Demo entry point: always visible, skips login without saving a session,
  // so the next launch starts from Welcome again (see SplashScreen).
  void openDemoHome()=>replaceAllWith(context,const HomeDashboardScreen());
  Widget demoButton()=>SizedBox(width:double.infinity,child:OutlinedButton.icon(key:const ValueKey('oxro_demo_button'),onPressed:busy?null:openDemoHome,icon:const Icon(Icons.play_circle_outline,size:18),label:const Text('View Demo',style:TextStyle(fontSize:13,fontWeight:FontWeight.w500)),style:OutlinedButton.styleFrom(foregroundColor:_ink,backgroundColor:Colors.white,side:const BorderSide(color:Color(0xCCC4C5DA)),shape:const StadiumBorder(),padding:const EdgeInsets.symmetric(vertical:13,horizontal:12))));
  Widget image(String name,{double? width,double? height,BoxFit fit=BoxFit.contain})=>Image.asset('$_asset$name',width:width,height:height,fit:fit,filterQuality:FilterQuality.medium);
  Widget brand({double size=32,double textSize=28})=>Row(mainAxisSize:MainAxisSize.min,children:[ClipRRect(borderRadius:BorderRadius.circular(8),child:image('oxro_logo.jpg',width:size,height:size)),const SizedBox(width:8),Text('OXRO',style:TextStyle(color:Colors.white,fontSize:textSize,fontWeight:FontWeight.w900,letterSpacing:-.6))]);
  Widget cta(String label,VoidCallback action,{IconData icon=Icons.arrow_forward,List<Color> gradientColors=_ctaGradient})=>Semantics(button:true,child:Material(color:Colors.transparent,child:InkWell(key:ValueKey('oxro_cta_$label'),onTap:busy?null:action,borderRadius:BorderRadius.circular(99),child:Ink(decoration:BoxDecoration(gradient:LinearGradient(colors:gradientColors,stops:gradientColors.length==3?const [0,.5,1]:null),borderRadius:BorderRadius.circular(99),boxShadow:[BoxShadow(color:_orange.withValues(alpha:.23),blurRadius:12,offset:const Offset(0,4))]),child:Padding(padding:const EdgeInsets.symmetric(vertical:14,horizontal:16),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[if(busy)const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white))else ...[Flexible(child:Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w600,color:Colors.white))),const SizedBox(width:8),Icon(icon,size:18,color:Colors.white)]]))))));
  Widget bar()=>Container(width:56,height:4,decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),gradient:const LinearGradient(colors:[_navy,_orange,Color(0xFFFFB703)])));
  Widget feedbackBox()=>feedback.isEmpty?const SizedBox.shrink():Padding(padding:const EdgeInsets.only(top:8),child:Text(feedback,style:const TextStyle(color:_orange,fontSize:12,fontWeight:FontWeight.w600)));
  Widget field(String key,String title,{IconData? icon,TextInputType keyboard=TextInputType.text,bool required=true,bool password=false,String? Function(String?)? check,List<TextInputFormatter>? formatters})=>Padding(padding:const EdgeInsets.only(bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text((_demoSetupNavigation&&screen.index>=PartnerScreen.business.index||_demoAuthNavigation&&screen==PartnerScreen.createAccount)?title.replaceAll(' *',''):title,style:const TextStyle(color:_ink,fontSize:13,fontWeight:FontWeight.w600)),const SizedBox(height:6),TextFormField(key:ValueKey('oxro_field_$key'),controller:c(key),obscureText:password&&hide,keyboardType:keyboard,inputFormatters:formatters,style:const TextStyle(fontSize:14,color:_ink),decoration:InputDecoration(hintText:title.replaceAll(' *',''),filled:true,fillColor:_field,isDense:true,contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:13),prefixIcon:icon==null?null:Icon(icon,size:20,color:password?_orange:_ink),suffixIcon:password?IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility_off_outlined:Icons.visibility_outlined,size:20)):null,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:const BorderSide(color:_line)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:const BorderSide(color:_line)),focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:const BorderSide(color:_orange))),validator:check??((v)=>required&&(v==null||v.trim().isEmpty)?'Required':null))]));
  String? emailCheck(String? v)=>RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v?.trim()??'')?null:'Enter a valid email address';
  Widget label(String s)=>Padding(padding:const EdgeInsets.only(top:8,bottom:8),child:Text(s,style:const TextStyle(color:_ink,fontWeight:FontWeight.w700,fontSize:14)));
  Widget options(List<String> labels,int selected,ValueChanged<int> onChange)=>Wrap(spacing:8,runSpacing:8,children:List.generate(labels.length,(i)=>ChoiceChip(label:Text(labels[i]),selected:i==selected,selectedColor:const Color(0xFFFFDBC8),labelStyle:TextStyle(color:i==selected?_orange:_muted,fontSize:12),onSelected:(_)=>onChange(i))));
  Widget drop(String value,List<String> items,ValueChanged<String?> changed)=>DropdownButtonFormField<String>(key:ValueKey(value),initialValue:value,isExpanded:true,decoration:InputDecoration(filled:true,fillColor:_field,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:_line))),style:const TextStyle(fontSize:13,color:_ink),items:items.map((x)=>DropdownMenuItem(value:x,child:Text(x,overflow:TextOverflow.ellipsis))).toList(),onChanged:changed);
  Widget uploadButton(String kind)=>OutlinedButton.icon(onPressed:busy?null:()=>upload(kind),icon:const Icon(Icons.upload_file,size:18),label:Text(_uploads.containsKey(kind)?'$kind selected':'Upload $kind'));
  Widget reveal(Widget child,{int delay=0,bool pop=false,bool fade=false}) {
    if(MediaQuery.of(context).disableAnimations)return child;
    final duration=pop?460:420;
    return TweenAnimationBuilder<double>(
      tween:Tween(begin:0.0,end:1.0),
      duration:Duration(milliseconds:duration+delay),
      child:child,
      builder:(context,t,child){
        final raw=((t*(duration+delay)-delay)/duration).clamp(0.0,1.0).toDouble();
        final x=const Cubic(.16,1,.3,1).transform(raw);
        final result=pop?Transform.scale(scale:.8+.2*Curves.easeOutBack.transform(raw),child:child):Transform.translate(offset:Offset(0,14*(1-x)),child:child);
        return fade?Opacity(opacity:x,child:result):result;
      },
    );
  }
  Widget top({String? step})=>reveal(Padding(padding:const EdgeInsets.fromLTRB(24,20,24,40),child:Row(children:[IconButton(onPressed:back,style:IconButton.styleFrom(backgroundColor:Colors.white.withValues(alpha:.1),foregroundColor:Colors.white),icon:const Icon(Icons.arrow_back)),Expanded(child:Center(child:Column(children:[brand(size:28,textSize:20),const SizedBox(height:6),Container(width:48,height:4,decoration:BoxDecoration(color:const Color(0xFFFF7A00),borderRadius:BorderRadius.circular(99)))]))),SizedBox(width:44,child:step==null?null:Text(step,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.bold)))])));
  Widget sheet({required String title,required String subtitle,required String art,required List<Widget> children,String? step})=>LayoutBuilder(builder:(context,box)=>SingleChildScrollView(
    keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,
    child:ConstrainedBox(constraints:BoxConstraints(minHeight:box.maxHeight),child:Column(children:[
      top(step:step),
      reveal(Container(width:double.infinity,constraints:BoxConstraints(minHeight:math.max(0.0,box.maxHeight-116)),decoration:const BoxDecoration(color:Colors.white,borderRadius:BorderRadius.vertical(top:Radius.circular(28))),child:Padding(padding:const EdgeInsets.fromLTRB(20,0,20,28),child:Column(children:[
        Transform.translate(offset:const Offset(0,-38),child:reveal(Container(width:96,height:96,decoration:BoxDecoration(color:_navy,borderRadius:BorderRadius.circular(20),border:Border.all(color:Colors.white,width:4),boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.13),blurRadius:12)]),child:ClipRRect(borderRadius:BorderRadius.circular(16),child:image(art,fit:BoxFit.cover))),delay:120,pop:true)),
        Transform.translate(offset:const Offset(0,-24),child:reveal(Column(children:[bar(),const SizedBox(height:10),Text(title,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:24,color:Color(0xFF191B25))),const SizedBox(height:4),Text(subtitle,textAlign:TextAlign.center,style:const TextStyle(fontSize:12,color:_muted,height:1.5))]),delay:120)),
        Material(type:MaterialType.transparency,child:Form(key:_form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[for(int i=0;i<children.length;i++)reveal(children[i],delay:math.min(420,180+60*i)),feedbackBox()]))),
      ]))),delay:60),
    ]))));
  Widget welcome()=>LayoutBuilder(builder:(context,b)=>SingleChildScrollView(child:ConstrainedBox(constraints:BoxConstraints(minHeight:b.maxHeight),child:Column(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Padding(padding:const EdgeInsets.fromLTRB(16,32,16,0),child:Column(children:[Align(alignment:Alignment.centerRight,child:TextButton(onPressed:()=>setState(()=>slide=2),style:TextButton.styleFrom(backgroundColor:Colors.white.withValues(alpha:.1),foregroundColor:Colors.white),child:const Text('Skip'))),brand(size:36),const SizedBox(height:6),Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:5),decoration:BoxDecoration(color:_brown,borderRadius:BorderRadius.circular(30)),child:const Text('Restaurant Partner',style:TextStyle(color:Colors.white,fontSize:11)))])),SizedBox(height:math.min(330.0,b.maxWidth*.88),child:Stack(alignment:Alignment.center,children:[Container(width:280,height:280,decoration:BoxDecoration(shape:BoxShape.circle,gradient:RadialGradient(colors:[const Color(0xFFFF7A00).withValues(alpha:.2),Colors.transparent]))),Container(width:240,height:240,decoration:BoxDecoration(shape:BoxShape.circle,gradient:RadialGradient(colors:[const Color(0xFF0047FF).withValues(alpha:.2),Colors.transparent]))),AnimatedSwitcher(duration:MediaQuery.of(context).disableAnimations?Duration.zero:const Duration(milliseconds:540),transitionBuilder:(child,a)=>FadeTransition(opacity:a,child:SlideTransition(position:Tween(begin:const Offset(.12,0),end:Offset.zero).animate(CurvedAnimation(parent:a,curve:Curves.easeOutCubic)),child:ScaleTransition(scale:Tween(begin:.92,end:1.0).animate(a),child:child))),child:AnimatedBuilder(key:ValueKey(slide),animation:_float,child:image(_slideImages[slide],width:math.min(310.0,b.maxWidth-24),height:math.min(310.0,b.maxWidth-24)),builder:(context,child)=>Transform.translate(offset:Offset(0,MediaQuery.of(context).disableAnimations?0:-3+3*math.cos(_float.value*2*math.pi)),child:child)))])),Container(margin:const EdgeInsets.fromLTRB(14,8,14,20),padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:Colors.white.withValues(alpha:.97),borderRadius:BorderRadius.circular(28)),child:Column(children:[bar(),const SizedBox(height:16),AnimatedSwitcher(duration:MediaQuery.of(context).disableAnimations?Duration.zero:const Duration(milliseconds:380),transitionBuilder:(child,a)=>FadeTransition(opacity:a,child:SlideTransition(position:Tween(begin:const Offset(.08,0),end:Offset.zero).animate(a),child:child)),child:Column(key:ValueKey(slide),children:[CircleAvatar(radius:22,backgroundColor:const Color(0xFFFFDBC8),foregroundColor:_brown,child:Icon(_slideIcons[slide])),const SizedBox(height:8),Text(_slideTitles[slide],textAlign:TextAlign.center,style:const TextStyle(color:_navy,fontSize:24,fontWeight:FontWeight.w800)),const SizedBox(height:8),Text(_slideBodies[slide],textAlign:TextAlign.center,style:const TextStyle(color:_muted,fontSize:14,height:1.45))])),const SizedBox(height:16),Row(mainAxisAlignment:MainAxisAlignment.center,children:List.generate(3,(i)=>GestureDetector(onTap:()=>setState(()=>slide=i),child:Padding(padding:const EdgeInsets.all(5),child:AnimatedContainer(duration:const Duration(milliseconds:220),height:8,width:slide==i?24:8,decoration:BoxDecoration(color:slide==i?_brown:_line,borderRadius:BorderRadius.circular(20))))))),const SizedBox(height:12),cta(slide==2?'Get Started':'Next',()=>slide==2?go(PartnerScreen.login):setState(()=>slide++)),const SizedBox(height:10),demoButton()]))]))));
  // Login-only layout from the supplied HTML: email + password form.
  // Demo sign-in bypasses OTP; real sign-in offers the existing email-code flow explicitly.
  Widget login() => LayoutBuilder(builder: (context, b) {
    final width = b.maxWidth;
    final artHeight = width * 508 / 337;
    Widget glide(Widget child,{int delay=0})=>reveal(child,delay:delay);
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: b.maxHeight),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF0D2148), Color(0xFF081A3C), Color(0xFF050F28)],
          )),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(top: 112, left: 0, right: 0, height: artHeight,
                child: IgnorePointer(child: Stack(fit: StackFit.expand, children: [
                  Image.asset('${_asset}login_burger_chefs.gif', fit: BoxFit.contain,
                    alignment: Alignment.topCenter, filterQuality: FilterQuality.medium),
                  const Align(alignment: Alignment.topCenter, child: SizedBox(height: 80,
                    width: double.infinity, child: DecoratedBox(decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Color(0xFF0D2148), Color(0xA60D2148), Color(0x000D2148)],
                        stops: [0, .5, 1]))))),
                  const Align(alignment: Alignment.bottomCenter, child: SizedBox(height: 128,
                    width: double.infinity, child: DecoratedBox(decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter,
                        colors: [Color(0xFF050F28), Color(0xBF081A3C), Color(0x00081A3C)],
                        stops: [0, .5, 1]))))),
                ])),
              ),
              ConstrainedBox(constraints: BoxConstraints(minHeight: b.maxHeight),
                child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  glide(Padding(padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 290),
                      child: Column(children: [
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Container(width: 32, height: 32, clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xB360A5FA)),
                              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))]),
                            child: image('oxro_logo.jpg', fit: BoxFit.cover)),
                          const SizedBox(width: 8),
                          const Text('OXRO', style: TextStyle(color: Colors.white, fontSize: 28,
                            fontWeight: FontWeight.w800, letterSpacing: -.6, height: 1)),
                        ]),
                        const SizedBox(height: 8),
                        const Text('Welcome Back!', style: TextStyle(color: Colors.white,
                          fontWeight: FontWeight.w800, fontSize: 24, height: 1.25)),
                        const SizedBox(height: 4),
                        Container(width: 48, height: 4, decoration: BoxDecoration(
                          color: const Color(0xFFFF7A00), borderRadius: BorderRadius.circular(99))),
                        const SizedBox(height: 4),
                        const Text('Login to manage your restaurant orders, menu and more.',
                          textAlign: TextAlign.center, style: TextStyle(color: Color(0xF2FFFFFF),
                            fontSize: 12, height: 1.4)),
                      ]),
                    ),
                  )),
                  // Reserve the entire illustrated chef area before the form.
                  SizedBox(height: width * .81),
                  glide(Container(
                    margin: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    decoration: BoxDecoration(color: const Color(0xF2FFFFFF),
                      borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0x99FFFFFF)),
                      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 25, offset: Offset(0, 12))]),
                    child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Center(child: Container(width: 56, height: 4, decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99), gradient: const LinearGradient(
                          colors: [Color(0xFF071230), Color(0xFFEA580C), Color(0xFFFFB13D)])))),
                      const SizedBox(height: 14),
                      glide(TextFormField(key: const ValueKey('oxro_field_loginEmail'), controller: c('loginEmail'),
                        keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email],
                        validator: _demoAuthNavigation ? null : emailCheck, enabled: !busy,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(fontSize: 14, color: _ink),
                        decoration: InputDecoration(hintText: 'Email address', hintStyle: const TextStyle(color: _muted, fontSize: 14),
                          filled: true, fillColor: _field, isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                          prefixIcon: const SizedBox(width: 46, child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                            Icon(Icons.mail_outline, color: _ink, size: 18), SizedBox(width: 10),
                            SizedBox(height: 20, child: VerticalDivider(width: 1, thickness: 1, color: _line)),
                            SizedBox(width: 4),
                          ])),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: _line)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: Color(0x99C4C5DA))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: _ink))),
                      ),delay:120),
                      const SizedBox(height: 12),
                      glide(TextFormField(key: const ValueKey('oxro_field_loginPassword'),
                        controller: c('loginPassword'), obscureText: hide, enabled: !busy,
                        keyboardType: TextInputType.visiblePassword, textInputAction: TextInputAction.done,
                        enableSuggestions: false, autocorrect: false,
                        autofillHints: const [AutofillHints.password],
                        validator: _demoAuthNavigation ? null : (v) => (v ?? '').length < 6
                          ? 'Please enter your password (at least 6 characters).' : null,
                        onFieldSubmitted: (_) => signIn(),
                        style: const TextStyle(fontSize: 14, color: _ink),
                        decoration: InputDecoration(
                          hintText: 'Password', hintStyle: const TextStyle(color: _muted, fontSize: 14),
                          filled: true, fillColor: _field, isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                          prefixIcon: const SizedBox(width: 46, child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                            Icon(Icons.lock_outline, color: _orange, size: 18), SizedBox(width: 10),
                            SizedBox(height: 20, child: VerticalDivider(width: 1, thickness: 1, color: _line)),
                            SizedBox(width: 4),
                          ])),
                          suffixIcon: IconButton(
                            tooltip: hide ? 'Show password' : 'Hide password',
                            onPressed: busy ? null : () => setState(() => hide = !hide),
                            color: _muted, iconSize: 19,
                            icon: Icon(hide ? Icons.visibility_off_outlined : Icons.visibility_outlined)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: _line)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: Color(0x99C4C5DA))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: Color(0xFFEA580C)))),
                      ),delay:120),
                      const SizedBox(height: 8),
                      glide(Row(children: [
                        Expanded(child: InkWell(
                          onTap: busy ? null : () { setState(() => remember = !remember); unawaited(_saveLoginEmail(val('loginEmail'))); },
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            SizedBox(width: 24, height: 36, child: Checkbox(
                              value: remember, activeColor: _ink,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              onChanged: busy ? null : (value) { setState(() => remember = value ?? false); unawaited(_saveLoginEmail(val('loginEmail'))); },
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap)),
                            const SizedBox(width: 5),
                            const Flexible(child: Text('Remember me', style: TextStyle(fontSize: 12, color: _muted))),
                          ]))),
                        TextButton(onPressed: busy ? null : () => _offerEmailCode(forgot: true),
                          style: TextButton.styleFrom(foregroundColor: _orange, padding: const EdgeInsets.symmetric(horizontal: 4),
                            minimumSize: const Size(0, 36), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                          child: const Text('Forgot Password?', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
                      ]),delay:180),
                      if (feedback.isNotEmpty) feedbackBox(),
                      const SizedBox(height: 12),
                      glide(cta('Sign In', signIn),delay:240),
                      const SizedBox(height: 14),
                      const Row(children: [Expanded(child: Divider(color: _line)), Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12), child: Text('OR',
                          style: TextStyle(fontSize: 11, letterSpacing: 1.2, color: _muted))), Expanded(child: Divider(color: _line))]),
                      const SizedBox(height: 12),
                      glide(OutlinedButton(onPressed: busy ? null : google,
                        style: OutlinedButton.styleFrom(foregroundColor: _ink, backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xCCC4C5DA)), shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12)),
                        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          _GoogleMark(), SizedBox(width: 10), Flexible(child: Text('Continue with Google', maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)))])),delay:300),
                      const SizedBox(height: 10),
                      glide(demoButton(),delay:320),
                      const SizedBox(height: 8),
                      Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                        const Text('New to OXRO?', style: TextStyle(fontSize: 12, color: _muted)),
                        TextButton(onPressed: busy ? null : () => go(PartnerScreen.createAccount),
                          style: TextButton.styleFrom(foregroundColor: _orange, padding: const EdgeInsets.symmetric(horizontal: 4)),
                          child: const Text('Create Account', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
                      ]),
                    ])),
                  ),delay:60),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  });
  Widget create()=>sheet(title:'Create Account',subtitle:'Set up your restaurant partner account',art:'restaurant_storefront.png',children:[field('owner','Owner / Manager Name *',icon:Icons.person_outline),field('restaurant','Restaurant Name *',icon:Icons.storefront),field('email','Email Address *',icon:Icons.mail_outline,keyboard:TextInputType.emailAddress,check:emailCheck),field('phone','Phone Number *',icon:Icons.call,keyboard:TextInputType.phone,check:(v)=>RegExp(r'^[6-9]\d{9}$').hasMatch(v??'')?null:'Enter a valid 10-digit mobile number'),field('city','City *'),cta('Create Account',sendCode),Row(mainAxisAlignment:MainAxisAlignment.center,children:[const Flexible(child:Text('Already have an account?',style:TextStyle(fontSize:12),maxLines:1,overflow:TextOverflow.ellipsis)),TextButton(onPressed:()=>go(PartnerScreen.login),child:const Text('Sign in'))])]);
  Widget otpEntry()=>FormField<String>(
    key:const ValueKey('oxro_field_otp'),
    initialValue:val('otp'),
    validator:(_)=>val('otp').length==6?null:'Enter 6 digits',
    builder:(state)=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      SizedBox(height:48,child:Stack(fit:StackFit.expand,children:[
        ValueListenableBuilder<TextEditingValue>(valueListenable:c('otp'),builder:(context,value,_)=>Row(children:[for(int i=0;i<6;i++)...[
          if(i>0)const SizedBox(width:8),Expanded(child:Container(alignment:Alignment.center,decoration:BoxDecoration(color:_field,borderRadius:BorderRadius.circular(12),border:Border.all(color:i<=value.text.length?_navy:_line)),child:Text(i<value.text.length?value.text[i]:'',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w700,color:_ink))))
        ]])),
        Semantics(label:'6-digit verification code',child:TextField(controller:c('otp'),enabled:!busy,keyboardType:TextInputType.number,autofillHints:const [AutofillHints.oneTimeCode],inputFormatters:[FilteringTextInputFormatter.digitsOnly,LengthLimitingTextInputFormatter(6)],showCursor:false,enableInteractiveSelection:true,style:const TextStyle(color:Colors.transparent,fontSize:20),decoration:const InputDecoration(border:InputBorder.none,enabledBorder:InputBorder.none,focusedBorder:InputBorder.none,filled:false,contentPadding:EdgeInsets.zero),onChanged:state.didChange)),
      ])),
      if(state.hasError)Padding(padding:const EdgeInsets.only(top:6),child:Text(state.errorText!,style:const TextStyle(color:Color(0xFFBA1A1A),fontSize:12))),
    ]));
  Widget otp()=>sheet(title:'Verify your email',subtitle:'Enter the 6-digit verification code sent to',art:'email_verification.png',children:[
    Center(child:Material(color:const Color(0xFFFFDBC8),borderRadius:BorderRadius.circular(99),child:InkWell(borderRadius:BorderRadius.circular(99),onTap:busy?null:()=>go(_loginOtp?PartnerScreen.login:PartnerScreen.createAccount),child:Padding(padding:const EdgeInsets.symmetric(horizontal:12,vertical:6),child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.mail_outline,color:Color(0xFF321200),size:14),const SizedBox(width:6),Flexible(child:Text(_loginOtp ? val('loginEmail') : val('email'), style:const TextStyle(fontSize:13,color:Color(0xFF321200),fontWeight:FontWeight.w500))),const SizedBox(width:6),const Icon(Icons.edit_outlined,size:13,color:Color(0xFF321200))]))))),
    const SizedBox(height:18),otpEntry(),const SizedBox(height:8),
    TextButton(onPressed:_resendIn>0||busy?null:resend,child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.schedule,size:18,color:_brown),const SizedBox(width:6),Text(_resendIn>0?'Resend code in 00:${_resendIn.toString().padLeft(2,'0')}':'Resend code',style:const TextStyle(color:_muted,fontSize:12))])),
    if(_demoAuthNavigation)const Text('Demo preview: tap Verify & Continue without entering an OTP.',style:TextStyle(fontSize:12,color:_muted)),
    const SizedBox(height:12),cta('Verify & Continue',verify),const SizedBox(height:18),
    Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:_field,borderRadius:BorderRadius.circular(12),border:Border.all(color:const Color(0x80C4C5DA))),child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.verified_user_outlined,color:_navy,size:18),SizedBox(width:10),Expanded(child:Text('We use this email for payout statements, FSSAI renewal alerts, and order reports.',style:TextStyle(fontSize:12,color:_muted,height:1.5)))])),
  ]);
  Widget servicePage()=>LayoutBuilder(builder:(context,b)=>SingleChildScrollView(child:ConstrainedBox(constraints:BoxConstraints(minHeight:b.maxHeight),child:Padding(padding:const EdgeInsets.fromLTRB(16,24,16,24),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
    Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      reveal(Row(children:[ClipRRect(borderRadius:BorderRadius.circular(12),child:image('oxro_logo.jpg',width:40,height:40,fit:BoxFit.cover)),const SizedBox(width:8),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('OXRO Partner',style:TextStyle(color:Color(0xFFFFB703),fontSize:11,fontWeight:FontWeight.w500)),Text('Partner Onboarding',style:TextStyle(color:Colors.white,fontSize:13))])),Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:5),decoration:BoxDecoration(color:Colors.white.withValues(alpha:.1),borderRadius:BorderRadius.circular(99),border:Border.all(color:Colors.white.withValues(alpha:.15))),child:const Text('Step 1',style:TextStyle(color:Colors.white,fontSize:11)))])),
      const SizedBox(height:24),reveal(const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Select the service you want to register for',style:TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w700,height:1.25)),SizedBox(height:6),Text('You can update this later with our support team.',style:TextStyle(color:Color(0xBFFFFFFF),fontSize:14,height:1.4))]),delay:60),
      const SizedBox(height:24),
      for(int i=0;i<3;i++)reveal(Padding(padding:const EdgeInsets.only(bottom:16),child:Semantics(selected:service==i,button:true,child:Material(color:Colors.transparent,child:InkWell(key:ValueKey('oxro_service_$i'),onTap:busy?null:()=>setState(()=>service=i),borderRadius:BorderRadius.circular(20),child:AnimatedContainer(duration:const Duration(milliseconds:120),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20),border:Border.all(color:service==i?const Color(0xCC994700):Colors.transparent,width:2),boxShadow:const [BoxShadow(color:Color(0x33000000),blurRadius:15,offset:Offset(0,6))]),child:Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(['Both food delivery & dining','Food delivery only','Dining only'][i],style:const TextStyle(fontSize:18,fontWeight:FontWeight.w600,color:Color(0xFF191B25),height:1.25)),const SizedBox(height:6),Text(['List your restaurant on both the delivery and dining sections.','List your restaurant in the delivery section only.','List your restaurant in the dining section only.'][i],style:const TextStyle(fontSize:12,color:_muted,height:1.4)),const SizedBox(height:8),const Row(mainAxisSize:MainAxisSize.min,children:[Flexible(child:Text('Register now',style:TextStyle(color:_brown,fontSize:13,fontWeight:FontWeight.w500))),SizedBox(width:4),Icon(Icons.arrow_forward,color:_brown,size:16)])])),const SizedBox(width:8),Transform.scale(scale:1.08,child:image(['service_both.png','service_delivery.png','service_dining.png'][i],width:math.min(i==2?96.0:144.0,b.maxWidth*.34),height:i==2?96:112,fit:BoxFit.contain))])))))),delay:60*(i+1)),
    ]),
    Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[feedbackBox(),reveal(cta('Continue to Verification',chooseService),delay:180)]),
  ])))));
  // Business & Owner page — native version of the latest HTML.
  Widget _businessField(String key, String title, IconData icon,
      {Color iconColor=_navy,TextInputType keyboard=TextInputType.text}) {
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(_demoSetupNavigation ? title : '$title *',style:const TextStyle(color:Color(0xFF191B25),fontSize:13,fontWeight:FontWeight.w500)),
      const SizedBox(height:4),
      TextFormField(key:ValueKey('oxro_field_$key'),controller:c(key),keyboardType:keyboard,
        style:const TextStyle(fontSize:14,color:Color(0xFF191B25)),
        decoration:InputDecoration(isDense:true,filled:true,fillColor:_field,hintText:title,
          hintStyle:const TextStyle(color:_muted,fontSize:13),
          contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:12),
          prefixIconConstraints:const BoxConstraints(minWidth:45,minHeight:40),
          prefixIcon:SizedBox(width:45,child:Row(mainAxisSize:MainAxisSize.min,children:[const SizedBox(width:14),Icon(icon,color:iconColor,size:18),const SizedBox(width:10),Container(height:20,width:1,color:_line)])),
          border:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:Color(0x99C4C5DA))),
          enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:Color(0x99C4C5DA))),
          focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:_navy))),
        validator:(v)=>_demoSetupNavigation||(v?.trim().isNotEmpty??false)?null:'Required'),
    ]);
  }
  Widget _businessDiet()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(_demoSetupNavigation?'Dietary Type':'Dietary Type *',style:const TextStyle(color:Color(0xFF191B25),fontSize:13,fontWeight:FontWeight.w500)),
    const SizedBox(height:6),
    Row(children:[for(int i=0;i<_dietLabels.length;i++)...[
      if(i>0)const SizedBox(width:8),
      Expanded(child:Semantics(button:true,selected:preference==i,child:Material(color:Colors.transparent,child:InkWell(
        borderRadius:BorderRadius.circular(12),onTap:()=>setState(()=>preference=i),
        child:AnimatedContainer(duration:const Duration(milliseconds:120),padding:const EdgeInsets.symmetric(horizontal:4,vertical:10),
          decoration:BoxDecoration(color:preference==i?const Color(0xFFFFDBC8):_field,borderRadius:BorderRadius.circular(12),border:Border.all(color:preference==i?_brown:_line)),
          child:Text(_dietLabels[i],textAlign:TextAlign.center,style:TextStyle(fontSize:11,fontWeight:FontWeight.w500,color:preference==i?const Color(0xFF321200):_muted))))))),
    ]]),
  ]);
  Widget business()=>LayoutBuilder(builder:(context,b)=>SingleChildScrollView(
    keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,
    child:Column(children:[
      top(step:'1/7'),
      reveal(Container(width:double.infinity,constraints:BoxConstraints(minHeight:math.max(0.0,b.maxHeight-116)),
        decoration:const BoxDecoration(color:Colors.white,borderRadius:BorderRadius.vertical(top:Radius.circular(28))),
        child:Padding(padding:const EdgeInsets.fromLTRB(20,0,20,28),child:Form(key:_form,child:Column(mainAxisAlignment:MainAxisAlignment.spaceBetween,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Center(child:Transform.translate(offset:const Offset(0,-32),child:reveal(Container(width:80,height:80,decoration:BoxDecoration(color:_navy,borderRadius:BorderRadius.circular(20),border:Border.all(color:Colors.white,width:4),boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.15),blurRadius:12)]),child:ClipRRect(borderRadius:BorderRadius.circular(16),child:image('restaurant_storefront.png',fit:BoxFit.cover))),delay:120,pop:true))),
            Transform.translate(offset:const Offset(0,-18),child:reveal(Column(children:[bar(),const SizedBox(height:12),const Text('Business & Owner Details',textAlign:TextAlign.center,style:TextStyle(fontSize:24,fontWeight:FontWeight.w700,color:Color(0xFF191B25))),const SizedBox(height:4),const Text('Brand identity, contact & restaurant category',textAlign:TextAlign.center,style:TextStyle(fontSize:12,color:_muted,height:1.5))]),delay:120)),
            reveal(_businessField('restaurant','Restaurant / Brand Name',Icons.storefront_outlined),delay:180),const SizedBox(height:14),
            reveal(_businessField('owner','Owner / Manager Full Name',Icons.person_outline,iconColor:_brown),delay:180),const SizedBox(height:14),
            reveal(_businessField('phone','Order Alert Mobile',Icons.call_outlined,keyboard:TextInputType.phone),delay:240),const SizedBox(height:6),
            reveal(Material(color:_field,borderRadius:BorderRadius.circular(12),child:InkWell(borderRadius:BorderRadius.circular(12),onTap:()=>setState(()=>alerts=!alerts),child:Padding(padding:const EdgeInsets.fromLTRB(12,5,5,5),child:Row(children:[const Expanded(child:Text('Instant WhatsApp order & payout alerts',style:TextStyle(fontSize:12,color:_muted))),Checkbox(value:alerts,activeColor:_brown,materialTapTargetSize:MaterialTapTargetSize.shrinkWrap,visualDensity:VisualDensity.compact,onChanged:(v)=>setState(()=>alerts=v??false))])))),delay:240),
            const SizedBox(height:14),
            reveal(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(_demoSetupNavigation?'Restaurant Category':'Restaurant Category *',style:const TextStyle(color:Color(0xFF191B25),fontSize:13,fontWeight:FontWeight.w500)),const SizedBox(height:4),DropdownButtonFormField<String>(key:ValueKey('oxro_restaurant_category_$outlet'),initialValue:outlet,isExpanded:true,style:const TextStyle(fontSize:14,color:Color(0xFF191B25)),decoration:InputDecoration(isDense:true,filled:true,fillColor:_field,contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:12),border:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:Color(0x99C4C5DA))),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:Color(0x99C4C5DA))),focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:_navy))),items:_restaurantCategories.map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v){if(v!=null)setState((){outlet=v;preference=0;});})]),delay:300),
            if(!_isSweets)...[const SizedBox(height:14),reveal(_businessDiet(),delay:360)],
            // Keep the existing production verification fields; preview mode follows the HTML layout.
            if(!_demoSetupNavigation)...[const SizedBox(height:14),field('email','Owner Email *',keyboard:TextInputType.emailAddress,check:emailCheck),field('since','Operating Since *'),uploadButton('Owner Photo'),uploadButton('Identity Proof')],
          ]),
          Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[const SizedBox(height:24),feedbackBox(),reveal(cta('Save & Continue',()=>nextSetup(PartnerScreen.location)),delay:420)]),
        ])))),delay:60),
    ]),
  ));
  Widget location()=>sheet(title:'Location & Delivery Zone',subtitle:'Pin kitchen pickup point & set coverage radius',art:'map_pin.png',step:'2/7',children:[OxroLocationPicker(latitude:(_draft.setupDetails['pickupLatitude'] as num?)?.toDouble(),longitude:(_draft.setupDetails['pickupLongitude'] as num?)?.toDouble(),onAddress:(lat,lon,fields){if(!mounted||screen!=PartnerScreen.location)return;setState((){_draft.setupDetails['pickupLatitude']=lat;_draft.setupDetails['pickupLongitude']=lon;for(final e in fields.entries){c(e.key).text=e.value;}});}),const SizedBox(height:12),field('shop','Shop / Floor / Building *'),field('street','Street & Landmark *'),field('city','City *'),field('pin','Pincode *',keyboard:TextInputType.number),if(!kDemoSkipVerificationValidation)...[field('area','Area *'),field('district','District *'),uploadButton('Address Proof')],label('Delivery Coverage Radius'),options(['3 km','5 km','8 km','10 km'],[3,5,8,10].indexOf(radius),(i)=>setState(()=>radius=[3,5,8,10][i])),const SizedBox(height:18),cta('Confirm Location',()=>nextSetup(PartnerScreen.hours))]);
  Future<void> pickTime(int i,bool start) async {final t=await showTimePicker(context:context,initialTime:start?_opens[i]:_closes[i]);if(t!=null&&mounted){setState((){if(start){_opens[i]=t;}else{_closes[i]=t;}});}  }
  Widget hours()=>sheet(title:'Hours & Kitchen Prep',subtitle:'Weekly open schedule, dispatch SLA & packing fee',art:'operating_hours.png',step:'3/7',children:[for(int i=0;i<7;i++)Row(children:[Checkbox(value:_enabled[i],onChanged:(v)=>setState(()=>_enabled[i]=v??false)),SizedBox(width:34,child:Text(_days[i],style:const TextStyle(fontWeight:FontWeight.w600))),Expanded(child:TextButton(onPressed:_enabled[i]?()=>pickTime(i,true):null,child:Text(_opens[i].format(context),style:const TextStyle(fontSize:11)))),const Text('–'),Expanded(child:TextButton(onPressed:_enabled[i]?()=>pickTime(i,false):null,child:Text(_closes[i].format(context),style:const TextStyle(fontSize:11))))]),label('Average Kitchen Prep Time'),options(['15 min','20 min','30 min','45 min'],[15,20,30,45].indexOf(prep),(i)=>setState(()=>prep=[15,20,30,45][i])),label('Standard Packaging Charge'),drop(packaging,['Free Packaging (₹0)','Flat ₹15 per order','Flat ₹25 per order'],(v)=>setState(()=>packaging=v!)),const SizedBox(height:18),cta('Save Timings & Continue',()=>nextSetup(PartnerScreen.legal,check:false))]);
  Widget legal()=>sheet(title:'FSSAI, PAN & Tax Docs',subtitle:'Compliance verification for food safety & invoices',art:'legal_verification.png',step:'4/7',children:[if(!kDemoSkipVerificationValidation)...[field('legalName','Legal Business Name *'),uploadButton('Registration Certificate')],field('fssai','FSSAI Food License *',keyboard:TextInputType.number,formatters:[FilteringTextInputFormatter.digitsOnly,LengthLimitingTextInputFormatter(14)],check:(v)=>(v?.length??0)==14?null:'Enter 14 digits'),field('expiry','License validity',required:false),uploadButton('FSSAI PDF'),const SizedBox(height:10),field('pan','Business / Owner PAN *',check:(v)=>RegExp(r'^[A-Za-z]{5}[0-9]{4}[A-Za-z]$').hasMatch(v??'')?null:'Enter valid PAN'),uploadButton('PAN'),CheckboxListTile(contentPadding:EdgeInsets.zero,value:noGst,onChanged:(v)=>setState(()=>noGst=v??false),title:const Text('GST exempt (if applicable)',style:TextStyle(fontSize:13))),if(!noGst)field('gst','GSTIN (15-digit)',required:false,check:(v)=>(v??'').isEmpty||(v?.length??0)==15?null:'Enter 15 characters'),if(!noGst&&!kDemoSkipVerificationValidation)uploadButton('GST Certificate'),cta('Verify & Continue',()=>nextSetup(PartnerScreen.bank))]);
  Widget bank()=>sheet(title:'Bank & Payouts',subtitle:'Where OXRO settles your daily restaurant earnings',art:'bank_payout.png',step:'5/7',children:[
    field('holder','Account Holder / Business Name *'),
    field('account','Bank Account Number *',keyboard:TextInputType.number,formatters:[FilteringTextInputFormatter.digitsOnly]),
    field('ifsc','IFSC Code *',check:(v)=>RegExp(r'^[A-Za-z]{4}0[A-Za-z0-9]{6}$').hasMatch(v??'')?null:'Enter valid IFSC'),
    if(!_demoSetupNavigation)...[field('bankName','Bank Name *'),field('accountConfirm','Confirm Account Number *',keyboard:TextInputType.number,check:(v)=>v==val('account')?null:'Account numbers do not match'),field('bankBranch','Bank Branch *')],
    label('Settlement Cycle'),Row(children:[for(int i=0;i<2;i++)Expanded(child:Padding(padding:EdgeInsets.only(right:i==0?10:0),child:InkWell(onTap:()=>setState(()=>settlement=i),borderRadius:BorderRadius.circular(12),child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:settlement==i?const Color(0xFFFFDBC8):_field,borderRadius:BorderRadius.circular(12),border:Border.all(color:settlement==i?_brown:_line)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(i==0?'Daily Instant':'Weekly Cycle',style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:_ink)),const SizedBox(height:4),Text(i==0?'Next morning 9 AM':'Every Monday',style:const TextStyle(fontSize:12,color:_muted))])))))]),
    const SizedBox(height:12),uploadButton('Cancelled Cheque'),const SizedBox(height:20),cta('Save Bank & Continue',()=>nextSetup(PartnerScreen.terms))]);
  Widget clause(IconData icon,String title,String body,{bool boxed=false})=>Container(padding:const EdgeInsets.symmetric(vertical:12,horizontal:4),decoration:boxed?BoxDecoration(color:_field,borderRadius:BorderRadius.circular(12),border:Border.all(color:_line)):const BoxDecoration(border:Border(bottom:BorderSide(color:Color(0xFFF1F5F9)))),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[CircleAvatar(radius:18,backgroundColor:const Color(0xFFF1F5F9),foregroundColor:_navy,child:Icon(icon,size:19)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:_ink,fontSize:13,fontWeight:FontWeight.w600)),const SizedBox(height:4),Text(body,style:const TextStyle(color:_muted,fontSize:12,height:1.5))]))]));
  Future<void> _openTerms() async {
    final accepted=await showModalBottomSheet<bool>(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,builder:(ctx)=>FractionallySizedBox(heightFactor:.88,child:ClipRRect(borderRadius:const BorderRadius.vertical(top:Radius.circular(28)),child:Material(color:_field,child:SafeArea(top:false,child:Column(children:[
      Container(color:_navy,padding:const EdgeInsets.fromLTRB(20,12,12,12),child:Row(children:[const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Partner Terms & Conditions',style:TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w700)),SizedBox(height:4),Text('Tap any section to expand',style:TextStyle(color:Colors.white70,fontSize:12))])),IconButton(onPressed:()=>Navigator.pop(ctx),icon:const Icon(Icons.close,color:Colors.white))])),
      Expanded(child:ListView.separated(padding:const EdgeInsets.all(16),itemCount:_partnerTerms.length,separatorBuilder:(context,index)=>const SizedBox(height:8),itemBuilder:(context,i)=>Material(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12),side:const BorderSide(color:_line)),clipBehavior:Clip.antiAlias,child:ExpansionTile(initiallyExpanded:i==0,shape:const Border(),collapsedShape:const Border(),title:Text(_partnerTerms[i][0],style:const TextStyle(color:_ink,fontWeight:FontWeight.w600,fontSize:13)),children:[Padding(padding:const EdgeInsets.fromLTRB(16,0,16,16),child:Text(_partnerTerms[i][1],style:const TextStyle(color:_muted,fontSize:12,height:1.5)))])))),
      Container(color:Colors.white,padding:const EdgeInsets.all(16),child:cta("I've Read — Tick & Close",()=>Navigator.pop(ctx,true),icon:Icons.check_circle_outline)),
    ]))))));
    if(mounted&&accepted==true)setState(()=>confirm=true);
  }
  Widget terms()=>sheet(title:'Terms & Conditions',subtitle:'Review key terms before activating your restaurant',art:'setup_terms_agreement.jpeg',step:'6/7',children:[
    clause(Icons.verified_user_outlined,'KYC & Compliance','Valid FSSAI license, PAN, GST (where applicable), and verified bank details.'),
    clause(Icons.account_balance_outlined,'Commissions & Settlements','Net earnings settle to your registered bank account after agreed commissions and taxes.'),
    clause(Icons.shield_outlined,'Food Safety & Restricted Items',"Strict compliance with FSSAI hygiene standards and OXRO’s Restricted Items Policy."),
    const SizedBox(height:12),Material(color:const Color(0xFFF8FAFC),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:const BorderSide(color:_line)),clipBehavior:Clip.antiAlias,child:ListTile(onTap:_openTerms,leading:const Icon(Icons.description_outlined,color:_navy),title:const Text('Partner Terms & Conditions',style:TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:_ink)),subtitle:const Text('Full restaurant partner policy',style:TextStyle(fontSize:12,color:_muted)),trailing:const Text('Read ›',style:TextStyle(color:_orange,fontWeight:FontWeight.w600)))),
    if(!_demoSetupNavigation)...[label('Required restaurant photos'),uploadButton('Kitchen'),uploadButton('Packing'),uploadButton('Facade')],
    CheckboxListTile(value:confirm,onChanged:busy?null:(v)=>setState(()=>confirm=v??false),controlAffinity:ListTileControlAffinity.leading,activeColor:_ink,contentPadding:EdgeInsets.zero,title:const Text('I confirm that I have read, understood, and agree to the OXRO Partner Terms & Conditions and Restricted Food Items Policy.',style:TextStyle(fontSize:12,height:1.5,color:_muted))),
    const SizedBox(height:16),cta(_demoSetupNavigation&&!confirm?'Continue':'Accept & Continue',submit),
  ]);
  String get _restaurantLabel=>val('restaurant').isNotEmpty?val('restaurant'):_draft.restaurantName.isNotEmpty?_draft.restaurantName:'Your restaurant';
  String get _referenceLabel=>'Not assigned';
  Future<void> _continueReview()async{
    if(_demoSetupNavigation&&kDemoSubmitToDashboard){go(PartnerScreen.complete);return;}
    await task(()async{final latest=await widget.verificationRepository.submission();if(!mounted)return;_submission=latest;if(latest?.status==VerificationStatus.approved){go(PartnerScreen.complete);}else if(latest!=null&&latest.status!=VerificationStatus.pending){replaceAllWith(context,DocumentationStatusScreen(submission:latest));}else{msg('Your application is still under review.');}});
  }
  Widget _summaryRow(String title,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:7),child:Row(children:[Expanded(child:Text(title,style:const TextStyle(fontSize:12,color:_muted))),const SizedBox(width:8),Flexible(child:Text(value,textAlign:TextAlign.end,style:const TextStyle(fontSize:13,color:_ink,fontWeight:FontWeight.w600)))]));
  Widget review()=>sheet(title:'Application Under Review',subtitle:'Thank you for registering with OXRO. Our onboarding team is reviewing your restaurant profile and compliance documents.',art:'setup_admin_review.jpeg',step:'7/7',children:[
    Center(child:Chip(avatar:const Icon(Icons.schedule,size:16,color:_brown),label:const Text('Under Review'),backgroundColor:const Color(0xFFFFDBC8),labelStyle:const TextStyle(color:_brown,fontSize:12))),const SizedBox(height:12),
    Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:_field,borderRadius:BorderRadius.circular(12),border:Border.all(color:_line)),child:Column(children:[_summaryRow('Restaurant',_restaurantLabel),const Divider(height:1),_summaryRow('Reference ID',_referenceLabel),const Divider(height:1),_summaryRow('Estimated Review Time','24–48 Hours')])),
    label('What happens next'),clause(Icons.verified_user_outlined,'Compliance & Payout Check','We verify your FSSAI certificate, PAN details, and bank account for seamless payouts.',boxed:true),const SizedBox(height:10),clause(Icons.notifications_active_outlined,'Approval Notification',"You’ll receive an SMS and email confirmation once your store is approved to go live.",boxed:true),const SizedBox(height:20),cta(_demoSetupNavigation?'Continue':'Check Approval Status',_continueReview),const SizedBox(height:12),const Text('Questions? Reach out to OXRO Partner Support',textAlign:TextAlign.center,style:TextStyle(fontSize:12,color:_muted)),
  ]);
  Widget complete()=>LayoutBuilder(builder:(context,b)=>SingleChildScrollView(child:ConstrainedBox(constraints:BoxConstraints(minHeight:b.maxHeight),child:Padding(padding:const EdgeInsets.fromLTRB(24,20,24,28),child:Column(mainAxisAlignment:MainAxisAlignment.spaceBetween,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(children:[IconButton(onPressed:back,icon:const Icon(Icons.arrow_back,color:Colors.white)),Expanded(child:Center(child:brand(size:28,textSize:20))),Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:Colors.white12,borderRadius:BorderRadius.circular(99)),child:Text(_demoSetupNavigation?'Preview':'Approved',style:const TextStyle(color:Color(0xFFFFB703),fontSize:11)))]),const SizedBox(height:20),
    reveal(Column(children:[const Text.rich(TextSpan(style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:28),children:[TextSpan(text:'Welcome to '),TextSpan(text:'OXRO!',style:TextStyle(color:Color(0xFFFF8738)))]),textAlign:TextAlign.center),const SizedBox(height:8),Text(_demoSetupNavigation?'$_restaurantLabel — approved screen preview.':'$_restaurantLabel is officially approved and ready to welcome customers.',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70,fontSize:14,height:1.5)),const SizedBox(height:8),AnimatedBuilder(animation:_float,child:image('restaurant_partner_approved.png',width:224,height:224),builder:(context,child)=>Transform.translate(offset:Offset(0,MediaQuery.of(context).disableAnimations?0:-3+3*math.cos(_float.value*2*math.pi)),child:child))]),delay:120),const SizedBox(height:20),
    reveal(Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(28),boxShadow:const [BoxShadow(color:Color(0x33000000),blurRadius:20,offset:Offset(0,8))]),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Center(child:bar()),const SizedBox(height:14),Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(_restaurantLabel,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w600,color:_ink)),Text('Partner ID: $_referenceLabel',style:const TextStyle(fontSize:12,color:Color(0xFF0035C5)))])),Chip(label:Text(_demoSetupNavigation?'Demo':'Active'),backgroundColor:const Color(0xFFDCFCE7),labelStyle:const TextStyle(color:Color(0xFF166534),fontSize:12))]),const Divider(color:_line),clause(Icons.restaurant_menu,'Publish Your Menu','Add dishes, pricing, and preparation times'),clause(Icons.receipt_long,'Manage Orders & Payouts','Track live deliveries and daily settlements'),const SizedBox(height:16),cta('Go to Partner Dashboard',dashboard),feedbackBox()])),delay:180),
  ])))));
  @override Widget build(BuildContext context)=>PopScope(canPop:screen==widget.initialScreen&&!busy,onPopInvokedWithResult:(didPop,result){if(!didPop&&!busy)back();},child:Scaffold(backgroundColor:_loginNavy,body:DecoratedBox(decoration:const BoxDecoration(gradient:_pageGradient),child:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:448),child:SizedBox.expand(child:KeyedSubtree(key:ValueKey(screen),child:_restoring?const Center(child:CircularProgressIndicator(color:Colors.white)):switch(screen){PartnerScreen.welcome=>welcome(),PartnerScreen.login=>login(),PartnerScreen.createAccount=>create(),PartnerScreen.verifyEmail=>otp(),PartnerScreen.service=>servicePage(),PartnerScreen.business=>business(),PartnerScreen.location=>location(),PartnerScreen.hours=>hours(),PartnerScreen.legal=>legal(),PartnerScreen.bank=>bank(),PartnerScreen.terms=>terms(),PartnerScreen.review=>review(),PartnerScreen.complete=>(_demoSetupNavigation||_submission?.status==VerificationStatus.approved)?complete():review()}))))))));
}

// Native drawing of the four paths from the source Google SVG; no plugin required.
class _GoogleMark extends StatelessWidget {const _GoogleMark();@override Widget build(BuildContext context)=>const SizedBox(width:20,height:20,child:CustomPaint(painter:_GooglePainter()));}
class _GooglePainter extends CustomPainter {const _GooglePainter();@override void paint(Canvas c,Size s){c.save();c.scale(s.width/24,s.height/24);void draw(int color,Path p)=>c.drawPath(p,Paint()..color=Color(color));draw(0xFF4285F4,Path()..moveTo(23.49,12.27)..cubicTo(23.49,11.48,23.42,10.73,23.29,10)..lineTo(12,10)..lineTo(12,14.3)..lineTo(18.45,14.3)..cubicTo(18.16,15.83,17.31,17.1,16.06,17.92)..lineTo(16.06,20.92)..lineTo(19.93,20.92)..cubicTo(22.19,18.84,23.49,15.77,23.49,12.27)..close());draw(0xFF34A853,Path()..moveTo(12,24)..cubicTo(15.24,24,17.95,22.93,19.93,21.1)..lineTo(16.06,18.1)..cubicTo(14.99,18.82,13.61,19.25,12,19.25)..cubicTo(8.88,19.25,6.23,17.14,5.28,14.3)..lineTo(1.28,17.4)..cubicTo(3.26,21.32,7.32,24,12,24)..close());draw(0xFFFBBC05,Path()..moveTo(5.28,14.3)..cubicTo(4.81,12.85,4.81,11.15,5.28,9.7)..lineTo(5.28,6.6)..lineTo(1.28,6.6)..cubicTo(-.43,10.05,-.43,13.95,1.28,17.4)..lineTo(5.28,14.3)..close());draw(0xFFEA4335,Path()..moveTo(12,4.75)..cubicTo(13.76,4.75,15.34,5.36,16.58,6.55)..lineTo(20.02,3.11)..cubicTo(17.95,1.19,15.24,0,12,0)..cubicTo(7.32,0,3.26,2.68,1.28,6.6)..lineTo(5.28,9.7)..cubicTo(6.23,6.86,8.88,4.75,12,4.75)..close());c.restore();}@override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;}
