import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/config/demo_config.dart';
import '../../../../app/session/session_service.dart';
import '../../../../app/widgets/oxro_bottom_nav.dart';
import '../../../../app/router/oxro_page_route.dart';
import '../../../verification/data/verification_repository.dart';
import '../../../verification/data/verification_models.dart';
import '../../../support/data/support_repository.dart';
import '../../../../app/api/partner_api.dart';

const _navy = Color(0xFF06163D), _blue = Color(0xFF0A2463), _bg = Color(0xFFFBF8FF), _field = Color(0xFFF3F2FF), _line = Color(0xFFC4C5DA), _ink = Color(0xFF191B25), _muted = Color(0xFF434657), _orange = Color(0xFFC2410C), _amber = Color(0xFFFFB703), _primary = Color(0xFF0035C5);
const _bankArt = 'assets/onboarding/bank_payout.png';
const _storeArt = 'assets/onboarding/restaurant_storefront.png';
const _coverArt = 'assets/onboarding/kitchen_prep.jpg';
const _logoArt = 'assets/onboarding/oxro_logo.jpg';
const _supportArt = 'assets/onboarding/restaurant_storefront.png';
const _repo = LocalVerificationRepository();
void _toast(BuildContext c, String s) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(s), backgroundColor: _navy, behavior: SnackBarBehavior.floating));
String _str(dynamic v, [String fallback = '']) => v == null || v.toString().trim().isEmpty ? fallback : v.toString();
Uint8List? _decode(dynamic v) { try { return v is String && v.isNotEmpty ? base64Decode(v) : null; } catch (_) { return null; } }
Widget _art(String path, {double? width, double? height, Uint8List? bytes, BoxFit fit = BoxFit.cover}) => bytes != null ? Image.memory(bytes,width:width,height:height,fit:fit) : Image.asset(path,width:width,height:height,fit:fit,errorBuilder:(_,_,_)=>SizedBox(width:width,height:height,child:const Center(child:Icon(Icons.storefront,color:_amber))));
Widget _heading(String s) => Text(s.toUpperCase(),style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700,letterSpacing:.7,color:_muted));
Widget _white(String s,{double size=14,bool bold=false})=>Text(s,style:TextStyle(color:Colors.white,fontSize:size,fontWeight:bold?FontWeight.w700:FontWeight.w400));
Widget _body(String s)=>Text(s,style:const TextStyle(fontSize:12,color:_muted,height:1.45));
Widget _title(String s)=>Text(s,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w600,color:_ink));
Widget _gap([double h=12])=>SizedBox(height:h);
Widget _card(List<Widget> children)=>Material(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:const BorderSide(color:Color(0xFFDADAEA))),clipBehavior:Clip.antiAlias,elevation:1,child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:children)));
Widget _cta(String label,VoidCallback? onTap,{bool darker=false})=>Material(color:Colors.transparent,borderRadius:BorderRadius.circular(40),clipBehavior:Clip.antiAlias,child:Ink(decoration:BoxDecoration(gradient:LinearGradient(colors:darker?const [Color(0xFFD45000),Color(0xFFB84200)]:const [Color(0xFFFF8738),Color(0xFFFF6A00),Color(0xFFE85D00)]),borderRadius:BorderRadius.circular(40)),child:InkWell(onTap:onTap,child:Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:15),child:Text(label,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:15,fontWeight:FontWeight.w600))))));
InputDecoration _dec(String hint)=>InputDecoration(hintText:hint,isDense:true,filled:true,fillColor:_field,contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:12),border:OutlineInputBorder(borderRadius:BorderRadius.circular(8),borderSide:const BorderSide(color:_line)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(8),borderSide:const BorderSide(color:_line)),focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(8),borderSide:const BorderSide(color:_primary,width:1.5)));
Widget _input(String label,TextEditingController c,{String hint='',int lines=1,TextInputType? keyboard,bool secret=false,List<TextInputFormatter>? formatters})=>Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text(label,style:const TextStyle(color:_muted,fontSize:11,fontWeight:FontWeight.w600)),_gap(5),TextField(controller:c,keyboardType:keyboard,maxLines:lines,obscureText:secret,inputFormatters:formatters,style:const TextStyle(fontSize:14,color:_ink),decoration:_dec(hint))]);
Widget _pair(Widget a,Widget b)=>Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:a),const SizedBox(width:10),Expanded(child:b)]);
Widget _choice(String label,bool selected,VoidCallback tap,{bool warm=false})=>Material(color:selected?(warm?const Color(0xFFFFDBC8):const Color(0xFFEDEDFB)):_field,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12),side:BorderSide(color:selected?(warm?_orange:_primary):_line)),child:InkWell(borderRadius:BorderRadius.circular(12),onTap:tap,child:Padding(padding:const EdgeInsets.symmetric(vertical:11,horizontal:7),child:Text(label,textAlign:TextAlign.center,style:TextStyle(fontSize:12,fontWeight:selected?FontWeight.w600:FontWeight.w400,color:selected?(warm?_orange:_primary):_muted)))));
Widget _badge(String label,{bool good=false})=>Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:4),decoration:BoxDecoration(color:good?const Color(0xFFECFDF5):const Color(0xFFFFF1E6),borderRadius:BorderRadius.circular(30)),child:Text(label,style:TextStyle(fontSize:11,fontWeight:FontWeight.w600,color:good?const Color(0xFF15803D):_orange)));
Widget _kv(String label,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Text(label,style:const TextStyle(fontSize:13,color:_muted))),const SizedBox(width:8),Expanded(child:Text(value,textAlign:TextAlign.end,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:_ink)))]));
Widget _link(String label,VoidCallback tap)=>ListTile(dense:true,contentPadding:EdgeInsets.zero,title:_title(label),trailing:const Icon(Icons.chevron_right,color:_muted),onTap:tap);
Widget _hero(String image,String label,String title,String sub,{double size=80})=>Row(children:[ClipRRect(borderRadius:BorderRadius.circular(16),child:_art(image,width:size,height:size)),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:_amber,letterSpacing:.5)),_gap(4),_white(title,size:20,bold:true),_gap(3),_white(sub,size:12)]))]);

class _SettingsPage extends StatelessWidget {
 const _SettingsPage({required this.title,required this.hero,required this.children});
 final String title; final Widget hero; final List<Widget> children; 
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:_bg,bottomNavigationBar:Material(color:Colors.white,child:OxroBottomNav(activeIndex:3)),body:SafeArea(bottom:false,child:LayoutBuilder(builder:(context,limits)=>SingleChildScrollView(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:560),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[_navy,_blue]),borderRadius:BorderRadius.vertical(bottom:Radius.circular(28))),child:Column(children:[SizedBox(height:52,child:Row(children:[IconButton(tooltip:'Back',onPressed:()=>Navigator.maybePop(context),icon:const Icon(Icons.arrow_back,color:Colors.white)),Expanded(child:Text(title,textAlign:TextAlign.center,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800,color:Colors.white))),const SizedBox(width:48)])),const Divider(height:1,color:Colors.white12),Padding(padding:const EdgeInsets.fromLTRB(16,12,16,32),child:hero)])),Transform.translate(offset:const Offset(0,-16),child:Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[for(final item in children)...[item,_gap(16)]]))) ])))))));
}

class RestaurantInfoScreen extends StatefulWidget {
 const RestaurantInfoScreen({super.key});
 @override State<RestaurantInfoScreen> createState()=>_RestaurantInfoScreenState();
}
class _RestaurantInfoScreenState extends State<RestaurantInfoScreen>{
 final fields=List.generate(8,(_)=>TextEditingController());
 Map<String,dynamic> profile={}; Uint8List? cover,avatar; String fssai=''; bool busy=true;
 String get name=>fields[0].text.trim().isEmpty?'Restaurant':fields[0].text.trim();
 @override void initState(){super.initState(); _load();}
 Future<void> _load() async {
  var p = await SessionService.partner() ?? {};
  try {
    final me = await PartnerApi.get('/partner/v1/auth/me');
    final server = me.body['partner'];
    if (server is Map) {
      p = {...p, ...Map<String, dynamic>.from(server)};
      await SessionService.savePartner(p);
    }
  } catch (_) {}
  final d = (await _repo.submission())?.draft ?? await _repo.loadDraft();
  if (!mounted) return;
  final vals = [
    _str(p['restaurantName'], _str(d?.restaurantName, kDemoAuth ? 'Royal Kitchens' : '')),
    _str(p['category'], _str(d?.setupDetails['outlet'], kDemoAuth ? 'Casual Dining' : '')),
    _str(p['timings'], kDemoAuth ? '10 AM - 11 PM' : ''),
    _str(p['cuisines'], kDemoAuth ? 'South Indian, Biryani, Chinese' : ''),
    _str(p['name'], _str(d?.ownerName)),
    _str(p['phone'], _str(d?.contact)),
    _str(p['email'], _str(d?.email)),
    _str(p['address'], _str(d?.restaurantAddress)),
  ];
  setState(() {
    profile = p;
    for (var i = 0; i < fields.length; i++) {
      fields[i].text = vals[i];
    }
    fssai = _str(d?.fssaiNumber);
    cover = _decode(p['profileCoverBase64']);
    avatar = _decode(p['profileAvatarBase64']);
    busy = false;
  });
 }
 Future<void> _pick(bool isCover) async {try{final file=await ImagePicker().pickImage(source:ImageSource.gallery,maxWidth:1200,maxHeight:900,imageQuality:75);if(file==null)return;final data=await file.readAsBytes();if(!mounted)return;setState((){if(isCover){cover=data;}else{avatar=data;}});}catch(_){if(mounted)_toast(context,'Unable to open gallery');}}
 Future<void> _save() async {setState(()=>busy=true); final p=await SessionService.partner()??profile; final values=fields.map((e)=>e.text.trim()).toList(); final body={...p,'restaurantName':values[0],'category':values[1],'timings':values[2],'cuisines':values[3],'name':values[4],'phone':values[5],'email':values[6],'address':values[7],if(cover!=null)'profileCoverBase64':base64Encode(cover!),if(avatar!=null)'profileAvatarBase64':base64Encode(avatar!)}; try{ final res=await PartnerApi.patch('/partner/v1/restaurant/profile', body); final server=res.body['partner']; final updated=server is Map?{...p,...Map<String,dynamic>.from(server)}:body; await SessionService.savePartner(updated); if(!mounted)return; setState((){profile=updated;busy=false;}); _toast(context,'Restaurant info saved'); } on PartnerApiException catch(e){ if(mounted){setState(()=>busy=false); _toast(context,e.message);} } catch(_){ await SessionService.savePartner(body); if(mounted){setState(()=>busy=false); _toast(context,'Saved locally (server unreachable)');} } }
 @override void dispose(){for(final c in fields){c.dispose();}super.dispose();}
 @override Widget build(BuildContext context)=>_SettingsPage(title:'Restaurant Info',hero:Column(children:[SizedBox(height:128,width:double.infinity,child:ClipRRect(borderRadius:BorderRadius.circular(16),child:Stack(fit:StackFit.expand,children:[_art(_coverArt,bytes:cover),const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Color(0x9906163D)]))),Positioned(right:10,bottom:10,child:TextButton.icon(style:TextButton.styleFrom(backgroundColor:Colors.white,foregroundColor:_ink,minimumSize:const Size(0,32)),onPressed:busy?null:()=>_pick(true),icon:const Icon(Icons.camera_alt,size:14),label:const Text('Change Cover',style:TextStyle(fontSize:11))))]))),_gap(),Row(children:[GestureDetector(onTap:busy?null:()=>_pick(false),child:Container(width:64,height:64,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:_amber,width:2)),child:ClipOval(child:_art(_storeArt,bytes:avatar)))),const SizedBox(width:12),               Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[ValueListenableBuilder<TextEditingValue>(valueListenable:fields[0],builder:(_,v,_)=>_white(name,size:20,bold:true)),_white(_str(fields[1].text,'Restaurant partner'),size:12),_gap(5),Text(fssai.isEmpty?'FSSAI not available':'FSSAI $fssai',style:const TextStyle(color:_amber,fontSize:11,fontWeight:FontWeight.w600))]))])]),children:busy?[const Center(child:CircularProgressIndicator())]:[_card([_heading('Outlet Details'),_gap(),_input('Restaurant Name',fields[0]),_gap(),_pair(_input('Category',fields[1]),_input('Timings',fields[2])),_gap(),_input('Cuisines',fields[3])]),_card([_heading('Owner & Address'),_gap(),_input('Owner Name',fields[4]),_gap(),_input('Primary Phone',fields[5],keyboard:TextInputType.phone),_gap(),_input('Business Email',fields[6],keyboard:TextInputType.emailAddress),_gap(),_input('Full Address',fields[7],lines:2)]),_cta('Save Restaurant Info',_save)]);
}

class BankPayoutsScreen extends StatefulWidget{const BankPayoutsScreen({super.key});@override State<BankPayoutsScreen> createState()=>_BankPayoutsScreenState();}
class _BankPayoutsScreenState extends State<BankPayoutsScreen>{
 VerificationDraft? draft; bool approved=false,ready=false; String cycle='T+1 Daily',upi='',bank='',holder='',masked='—',ifsc='',branch=''; List<Map<String,dynamic>> _payouts=const [];
 @override void initState(){super.initState();_load();}
  Future<void> _load()async{final s=await _repo.submission();final d=s?.draft??await _repo.loadDraft();Map<String,dynamic> p=await SessionService.partner()??{};Map<String,dynamic> req={};try{final me=await PartnerApi.get('/partner/v1/auth/me');final sp=me.body['partner'];if(sp is Map){p={...p,...Map<String,dynamic>.from(sp)};await SessionService.savePartner(p);}}catch(_){}try{final r=await PartnerApi.get('/partner/v1/bank-change');final active=r.body['activeBank'];final request=r.body['request'];if(active is Map){p={...p,'bank':Map<String,dynamic>.from(active)};} if(request is Map) req=Map<String,dynamic>.from(request);}catch(_){ } List<Map<String,dynamic>> payouts=[]; try{final pr=await PartnerApi.get('/partner/v1/payouts'); final list=(pr.body['payouts'] as List? ?? const []); payouts=list.whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList();}catch(_){ payouts=[]; } if(!mounted)return;final activeBank=p['bank'] is Map?Map<String,dynamic>.from(p['bank']):const <String,dynamic>{};final acc=_str(activeBank['accountLast4'],_str(d?.accountNumber,kDemoAuth?'2740':''));final accLast4=acc.length>4?acc.substring(acc.length-4):acc;setState((){draft=d;approved=s?.status==VerificationStatus.approved;bank=_str(activeBank['bankName'],_str(d?.bankName,kDemoAuth?'HDFC Bank':'—'));holder=_str(activeBank['accountHolder'],_str(d?.bankHolder,kDemoAuth?'Royal Kitchens Hospitality':'—'));masked=accLast4.isEmpty?'—':'•••• •••• $accLast4';ifsc=_str(activeBank['ifsc'],_str(d?.bankIfsc,kDemoAuth?'HDFC0001842':'—'));branch=_str(activeBank['branch'],_str(d?.bankBranch,kDemoAuth?'Anna Nagar East':'—'));upi=_str(p['upiId'],kDemoAuth?'royalkitchens@okhdfcbank':'');cycle=_str(p['settingsSettlementCycle'],_str(d?.setupDetails['settlementCycle']).toLowerCase().contains('weekly')?'Weekly (Mon)':'T+1 Daily');_payouts=payouts; ready=true; if(req['status']!=null){/* pending request exists */}});}
  Future<void> _cycle(String v)async{setState(()=>cycle=v);final p=await SessionService.partner()??{};await SessionService.savePartner({...p,'settingsSettlementCycle':v});try{await PartnerApi.patch('/partner/v1/restaurant/profile',{'settingsSettlementCycle':v});if(mounted)_toast(context,'Settlement preference saved');}catch(_){if(mounted)_toast(context,'Settlement preference saved locally');}}
  Future<void> _copyUpi()async{await Clipboard.setData(ClipboardData(text:upi));if(!mounted)return;_toast(context,'UPI ID copied');}
 @override Widget build(BuildContext context)=>_SettingsPage(title:'Bank & Payouts',hero:_hero(_bankArt,kDemoAuth?'NEXT SETTLEMENT · DEMO':'NEXT SETTLEMENT',kDemoAuth?'₹18,450':'Not available',kDemoAuth?'Tomorrow, 10:00 AM · Auto':'Connect payout service for live balance'),children:!ready?[const Center(child:CircularProgressIndicator())]:[_card([Row(children:[Expanded(child:_heading('Primary Bank Account')),_badge(approved?'Verified':kDemoAuth?'Demo':'Not verified',good:approved)]),_gap(),Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:_field,borderRadius:BorderRadius.circular(12)),child:Column(children:[_kv('Bank Name',bank),_kv('Account Holder',holder),_kv('Account Number',masked),_kv('IFSC Code',ifsc),_kv('Branch',branch)]))]),_card([_heading('UPI & Settlement Cycle'),_gap(),Row(children:[const Icon(Icons.qr_code_2,color:_primary),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_title(upi.isEmpty?'UPI not configured':upi),_body('Instant UPI Payouts')])),TextButton(onPressed:upi.isEmpty?null:_copyUpi,child:const Text('Copy'))]),_gap(),_pair(_choice('T+1 Daily',cycle=='T+1 Daily',()=>_cycle('T+1 Daily')),_choice('Weekly (Mon)',cycle=='Weekly (Mon)',()=>_cycle('Weekly (Mon)')))]),_card([_heading('Recent Payouts'),_gap(),if(_payouts.isEmpty) _body('No payouts yet.') else for(final p in _payouts.take(5))...[_payout('₹${(((p['amountPaise'] is num)?(p['amountPaise'] as num).toInt():int.tryParse('${p['amountPaise']}')??0)/100).toStringAsFixed(0)}', '${p['settledAt'] ?? ''} · UTR ${p['utr'] ?? '-'}'),const Divider()]]),_cta('Change Bank Account',()=>pushScreen(context,ChangeBankAccountScreen(current:'$bank $masked',holder:holder)))]);
 Widget _payout(String a,String b)=>Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_title(a),_body(b)])),_badge('Settled',good:true)]);
}

class ChangeBankAccountScreen extends StatefulWidget{const ChangeBankAccountScreen({super.key,required this.current,required this.holder});final String current,holder;@override State<ChangeBankAccountScreen> createState()=>_ChangeBankAccountScreenState();}
class _ChangeBankAccountScreenState extends State<ChangeBankAccountScreen>{
 final f=List.generate(6,(_)=>TextEditingController());String type='Current Account',reason='',proof='';PlatformFile? proofFile;bool sent=false,busy=false;
 @override void initState(){super.initState();f[0].text=widget.holder=='—'?'':widget.holder;}
 @override void dispose(){for(final c in f){c.dispose();}super.dispose();}
 Future<void> _attach()async{try{final r=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['pdf','jpg','jpeg','png'],withData:true);if(r!=null&&mounted)setState((){proofFile=r.files.single;proof=proofFile!.name;});}catch(_){if(mounted)_toast(context,'Unable to select proof');}}
 Future<void> _submit() async {if(f.any((c)=>c.text.trim().isEmpty)||!RegExp(r'^\d{9,18}$').hasMatch(f[2].text.trim())||f[2].text.trim()!=f[3].text.trim()||!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(f[4].text.trim().toUpperCase())||proofFile==null){_toast(context,'Complete all details, matching account numbers, IFSC and proof.');return;}
  setState(()=>busy=true);
  try{
    Uint8List? bytes=proofFile!.bytes;
    if(bytes==null && proofFile!.path!=null){ bytes = await File(proofFile!.path!).readAsBytes(); }
    if(bytes==null) throw Exception('No file bytes');
    final mime = proofFile!.extension?.toLowerCase()=='pdf'?'application/pdf':(proofFile!.extension?.toLowerCase()=='png'?'image/png':'image/jpeg');
    await PartnerApi.post('/partner/v1/bank-change', {
      'accountHolder':f[0].text.trim(),'bankName':f[1].text.trim(),'accountNumber':f[2].text.trim(),'accountConfirm':f[3].text.trim(),'ifsc':f[4].text.trim().toUpperCase(),'accountType':type,'branch':'','reason':f[5].text.trim(),
      'proof':{'fileName':proofFile!.name,'mime':mime,'base64':base64Encode(bytes)}
    });
    if(!mounted)return; setState((){sent=true;busy=false;}); f[2].clear(); f[3].clear();
  } on PartnerApiException catch(e){ if(mounted){setState(()=>busy=false); _toast(context,e.message);} }
  catch(_){ if(mounted){setState(()=>busy=false); _toast(context,'Could not submit bank change request.'); } }
 }
 @override Widget build(BuildContext context)=>_SettingsPage(title:'Change Bank Account',hero:_hero(_bankArt,'APPROVAL REQUIRED','Current: ${widget.current}','Updates apply after admin verification',size:64),children:sent?[_card([const Icon(Icons.hourglass_top,color:_orange,size:48),_gap(),const Text('Request Submitted',textAlign:TextAlign.center,style:TextStyle(fontSize:18,fontWeight:FontWeight.w700)),_gap(),_body('Your request was submitted. Existing account stays active until admin approval.'),_gap(),_cta('Back to Bank & Payouts',()=>Navigator.pop(context,true))])]:[_card([_heading('New Bank Account Details'),_gap(),_input('Account Holder Name',f[0]),_gap(),_input('Bank Name',f[1],hint:'e.g. ICICI Bank, SBI, Axis Bank'),_gap(),_input('New Account Number',f[2],hint:'Enter 9–18 digit account number',keyboard:TextInputType.number,secret:true,formatters:[FilteringTextInputFormatter.digitsOnly]),_gap(),_input('Re-enter Account Number',f[3],keyboard:TextInputType.number,formatters:[FilteringTextInputFormatter.digitsOnly]),_gap(),_input('IFSC Code',f[4],hint:'ICIC0000412'),_gap(),_heading('Account Type'),_gap(8),_pair(_choice('Current Account',type=='Current Account',()=>setState(()=>type='Current Account'),warm:true),_choice('Savings Account',type=='Savings Account',()=>setState(()=>type='Savings Account'),warm:true)),_gap(),OutlinedButton.icon(onPressed:_attach,icon:Icon(proof.isEmpty?Icons.upload_file:Icons.check_circle),label:Text(proof.isEmpty?'Upload Cancelled Cheque / Passbook':proof,maxLines:2,overflow:TextOverflow.ellipsis))]),_card([_heading('Reason for Change'),_gap(),Wrap(spacing:6,runSpacing:6,children:[for(final e in const {'Business Current A/C':'Switching to a business current account for GST settlements.','Old Account Closed':'Old bank account closed; moving payouts to active account.','IFSC Changed':'Branch / IFSC code updated by bank.'}.entries)ChoiceChip(label:Text(e.key,style:const TextStyle(fontSize:11)),selected:reason==e.key,onSelected:(_){setState((){reason=e.key;f[5].text=e.value;});})]),_gap(),_input('Request Reason *',f[5],lines:3,hint:'Explain why you want to change your bank account...')]),Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:const Color(0xFFFFDBC8),borderRadius:BorderRadius.circular(12)),child:_body('Your existing account will keep receiving payouts until admin approval.')),busy?const Center(child:CircularProgressIndicator()):_cta('Submit Change Request',_submit,darker:true)]);
}


class PartnerHelpScreen extends StatefulWidget{const PartnerHelpScreen({super.key});@override State<PartnerHelpScreen> createState()=>_PartnerHelpScreenState();}
class _PartnerHelpScreenState extends State<PartnerHelpScreen>{
  final _repo=SupportRepository(); final _note=TextEditingController(); final _subject=TextEditingController(); bool _loading=true,_sending=false; List<SupportFaq> _faqs=const []; SupportConfig _config=SupportConfig.empty; String _category='Other';
  static const _categories=['Payout & Settlement','Order or Rider Issue','Menu & Pricing','Account & Verification','Other'];
  @override void initState(){super.initState(); _load();}
  @override void dispose(){_note.dispose(); _subject.dispose(); super.dispose();}
  Future<void> _load() async { final results=await Future.wait([_repo.fetchFaqs(), _repo.fetchConfig()]); if(!mounted) return; setState((){_faqs=results[0] as List<SupportFaq>; _config=results[1] as SupportConfig; _loading=false;}); }
  Future<void> _launchUri(Uri uri) async { try{ final ok=await launchUrl(uri, mode: LaunchMode.externalApplication); if(!ok && mounted) _toast(context,'Unable to open'); } catch(_){ if(mounted) _toast(context,'Unable to open'); } }
  Future<void> _send() async { final note=_subject.text.trim().isEmpty?_note.text.trim():'${_subject.text.trim()}\n${_note.text.trim()}'; if(note.trim().isEmpty){_toast(context,'Enter issue details'); return;} setState(()=>_sending=true); try{ final r=await _repo.createTicket(categoryLabel:_category, note:note); if(!mounted)return; _subject.clear(); _note.clear(); setState(()=>_sending=false); _toast(context,'Ticket ${r.id} submitted (${r.status})'); } catch(_){ if(mounted){setState(()=>_sending=false); _toast(context,'Could not submit ticket'); } } }
  Widget _contactRow(IconData icon, String label, String value, Uri uri) => ListTile(contentPadding:EdgeInsets.zero,leading:Icon(icon,color:_orange),title:_title(label),subtitle:_body(value),trailing:IconButton(icon:const Icon(Icons.open_in_new,color:_primary),onPressed:()=>_launchUri(uri)));
  @override Widget build(BuildContext context)=>_SettingsPage(title:'Help & Support',hero:_hero(_supportArt,'PARTNER SUPPORT','We are here to help',_config.supportHours.isEmpty?'FAQs and ticket support':_config.supportHours),children:_loading?[const Center(child:CircularProgressIndicator())]:[
    _card([_heading('Contact Channels'),_gap(), if(_config.supportPhone.isEmpty && _config.supportEmail.isEmpty && _config.supportWhatsapp.isEmpty) _body('Direct contact channels are not configured yet. Use ticket support below.') else ...[
      if(_config.supportPhone.isNotEmpty) _contactRow(Icons.call,'Call Support',_config.supportPhone, Uri.parse('tel:${_config.supportPhone}')),
      if(_config.supportEmail.isNotEmpty) _contactRow(Icons.email_outlined,'Email Support',_config.supportEmail, Uri(scheme:'mailto', path:_config.supportEmail)),
      if(_config.supportWhatsapp.isNotEmpty) _contactRow(Icons.chat,'WhatsApp',_config.supportWhatsapp, Uri.parse('https://wa.me/${_config.supportWhatsapp.replaceAll(RegExp(r'[^0-9]'), '')}')),
    ]]),
    _card([_heading('FAQs'),_gap(), if(_faqs.isEmpty) _body('No FAQs available.') else for(final f in _faqs) ExpansionTile(tilePadding:EdgeInsets.zero,title:_title(f.question),children:[Padding(padding:const EdgeInsets.only(bottom:12),child:_body(f.answer))])]),
    _card([_heading('Raise Ticket'),_gap(),Wrap(spacing:8,runSpacing:8,children:[for(final c in _categories) ChoiceChip(label:Text(c,style:const TextStyle(fontSize:11)),selected:_category==c,onSelected:(_)=>setState(()=>_category=c))]),_gap(),_input('Subject (optional)',_subject,hint:'Order / payout / menu issue'),_gap(),_input('Describe issue',_note,lines:4,hint:'Add details (include order ID if any)'),_gap(),_sending?const Center(child:CircularProgressIndicator()):_cta('Submit Ticket',_send)]),
    _body('For urgent issues use in-app ticket so support can track it.'),
  ]);
}
class PartnerAboutScreen extends StatefulWidget{const PartnerAboutScreen({super.key});@override State<PartnerAboutScreen> createState()=>_PartnerAboutScreenState();}
class _PartnerAboutScreenState extends State<PartnerAboutScreen>{
  final _repo=SupportRepository(); SupportConfig _config=SupportConfig.empty; bool _loading=true;
  static const _appVersion='1.0.0'; static const _appVersionCode='1';
  @override void initState(){super.initState(); _load();}
  Future<void> _load() async { final c=await _repo.fetchConfig(); if(!mounted) return; setState((){_config=c; _loading=false;}); }
  Future<void> _openUrl(String url, String missingMsg) async { final u=url.trim(); if(u.isEmpty){_toast(context, missingMsg); return;} try{ final ok=await launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication); if(!ok && mounted) _toast(context,'Unable to open link'); } catch(_){ if(mounted) _toast(context,'Unable to open link'); } }
  void _checkUpdates(){ final latest=_config.latestVersionCode.trim(); if(latest.isEmpty && _config.updateUrl.trim().isEmpty){_toast(context,'You are on the latest version ($_appVersion).'); return;} if(latest.isNotEmpty && latest==_appVersionCode){_toast(context,'You are on the latest version ($_appVersion).'); return;} if(_config.updateUrl.trim().isNotEmpty){ _openUrl(_config.updateUrl,'Update link not available'); return;} _toast(context,'New version available ($latest). Please update from store.'); }
  @override Widget build(BuildContext context)=>_SettingsPage(title:'About App',hero:Column(children:[ClipRRect(borderRadius:BorderRadius.circular(16),child:_art(_logoArt,width:80,height:80)),_gap(),_white('OXRO Partner',size:24,bold:true),_gap(4),_white('Version $_appVersion',size:12)]),children:[_card([_heading("What's New in v$_appVersion"),_gap(),_feature(Icons.bolt,'Faster Order Acceptance','One-tap prep time selection and rider assignment.'),_gap(),_feature(Icons.account_balance_wallet,'Transparent T+1 Payouts','Track daily settlements and UTR references.'),_gap(),_feature(Icons.restaurant_menu,'Smart Menu Controls','Toggle item stock and kitchen hours anytime.')]),_card([_link('Partner Terms & Conditions',()=>pushScreen(context,const _TermsReadScreen())),const Divider(height:1),_link('Privacy Policy',()=>_openUrl(_config.privacyUrl,'Privacy policy not available')),const Divider(height:1),_link('Open Source Licenses',()=>showLicensePage(context:context,applicationName:'OXRO Partner',applicationVersion:_appVersion))]),_loading?const Center(child:CircularProgressIndicator()):_cta('Check for Updates',_checkUpdates),_body('© 2026 OXRO Technologies Pvt. Ltd.')]);
  Widget _feature(IconData icon,String title,String subtitle)=>Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:32,height:32,decoration:BoxDecoration(color:_field,borderRadius:BorderRadius.circular(10)),child:Icon(icon,size:18,color:_orange)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_title(title),_body(subtitle)]))]);}
class _TermsReadScreen extends StatelessWidget{const _TermsReadScreen();@override Widget build(BuildContext context)=>_SettingsPage(title:'Partner Terms & Conditions',hero:_white('Full restaurant partner policy',size:18,bold:true),children:[_card([for(final s in _settingsTerms)ExpansionTile(title:_title(s[0]),children:[Padding(padding:const EdgeInsets.only(bottom:12),child:_body(s[1]))])])]);}

const _settingsTerms = <List<String>>[
  ['1. Restaurant Registration', 'Restaurant partners must provide accurate and complete registration details, valid licenses, and keep credentials confidential.'],
  ['2. KYC and Document Verification', 'Submit required documents for verification. Incorrect, expired, or fraudulent documents may lead to rejection or suspension.'],
  ['3. Menu and Pricing', 'Keep menu, pricing, availability, and images accurate and up to date.'],
  ['4. Order Management', 'Accept/reject orders promptly and prepare accepted orders safely and on time.'],
  ['5. Food Quality and Hygiene', 'Follow applicable food safety and hygiene regulations at all times.'],
  ['6. Commission and Platform Charges', 'Platform commission/charges apply as communicated during onboarding.'],
  ['7. Payments and Settlements', 'Settlements are transferred to the registered bank account after applicable deductions.'],
  ['8. Order Cancellation and Refunds', 'Inform platform promptly if an order cannot be fulfilled; refunds handled per policy.'],
  ['9. Conduct and Behaviour', 'Partners and staff must behave professionally and must not engage in fraud or abuse.'],
  ['10. Platform Usage', 'Use the platform responsibly; accounts must not be transferred without approval.'],
  ['11. Account Suspension and Termination', 'Accounts may be suspended/terminated for policy violations, fraud, or safety issues.'],
  ['12. Liability', 'Restaurants are responsible for food preparation and quality; platform is a technology intermediary.'],
  ['13. Data and Privacy', 'Customer data must be used only for order fulfilment and related communication.'],
  ['14. Changes to Terms', 'Terms may be updated with notice through app/website/contact details.'],
  ['15. Governing Law and Jurisdiction', 'Governed by applicable laws of India; disputes subject to competent courts.'],
  ['16. Restricted & Prohibited Food Items Policy', 'Prohibited/unsafe/restricted items must not be listed, sold, or delivered.'],
  ['17. Mandatory Compliance', 'All listed items must comply with applicable laws and platform policy.'],
  ['18. Violation and Account Suspension', 'Violations may lead to listing removal, suspension, termination, or reporting.'],
  ['19. Partner Declaration', 'By registering, you confirm compliance with restricted-items and food safety policies.'],
  ['20. Acceptance and Agreement', 'By accepting, you confirm accuracy of information and agreement to platform terms.'],
];
