import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const brandBlue = Color(0xFF102B55);
const brandGold = Color(0xFFD6AE55);
const courses = ['DEL', 'CEL', 'ICDL', 'CIT', 'DIT'];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyCA4M0NRtZtus4SMZiHv0i5STLE6UcQFgs',
      appId: '1:750848795137:android:f92808da60fd8640f95600',
      messagingSenderId: '750848795137',
      projectId: 'ibda-academy-71915',
      storageBucket: 'ibda-academy-71915.firebasestorage.app',
    ),
  );
  runApp(const IbdaApp());
}

class IbdaApp extends StatelessWidget {
  const IbdaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'IBDA Academy',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: brandBlue, primary: brandBlue, secondary: brandGold),
      scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      appBarTheme: const AppBarTheme(backgroundColor: brandBlue, foregroundColor: Colors.white),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true, fillColor: Colors.white,
      ),
      useMaterial3: true,
    ),
    home: const AuthGate(),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, snap) {
      if (snap.connectionState == ConnectionState.waiting) return const LoadingPage();
      if (snap.data == null) return const LoginPage();
      return const AccountGate();
    },
  );
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class AccountGate extends StatelessWidget {
  const AccountGate({super.key});
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<DocumentSnapshot<Map<String,dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const LoadingPage();
        if (!snap.data!.exists) return const ProfileRepairPage();
        final data = snap.data!.data()!;
        if (data['status'] != 'approved') return PendingPage(name: data['name'] ?? '');
        return HomePage(isAdmin: data['role'] == 'admin', userName: data['name'] ?? 'Student', course: data['course'] ?? '');
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController(), password = TextEditingController();
  bool busy = false;
  String? error;
  Future<void> login() async {
    setState(() { busy = true; error = null; });
    try { await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.text.trim(), password: password.text); }
    on FirebaseAuthException catch (e) { setState(() => error = e.message ?? e.code); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override void dispose(){ email.dispose(); password.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 430), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.school, size: 72, color: brandGold),
        const Text('IBDA ACADEMY', textAlign: TextAlign.center, style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: brandBlue)),
        const Text('From Knowledge to Success', textAlign: TextAlign.center),
        const SizedBox(height: 30),
        TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.email))),
        const SizedBox(height: 12),
        TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock))),
        if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: const TextStyle(color: Colors.red))),
        const SizedBox(height: 18),
        FilledButton(onPressed: busy ? null : login, child: Text(busy ? 'Please wait...' : 'Sign in')),
        TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPage())), child: const Text('Create student account')),
      ]),
    ))),
  );
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override State<RegisterPage> createState() => _RegisterPageState();
}
class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController(), email = TextEditingController(), phone = TextEditingController(), pass = TextEditingController();
  String course = courses.first, language = 'English';
  bool busy = false;
  String? error;
  Future<void> register() async {
    if (name.text.trim().isEmpty || email.text.trim().isEmpty || pass.text.length < 6) {
      setState(() => error = 'Enter your name, email and a password of at least 6 characters.'); return;
    }
    setState(() {busy = true; error = null;});
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email.text.trim(), password: pass.text);
      await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
        'uid': cred.user!.uid, 'name': name.text.trim(), 'email': email.text.trim(),
        'phone': phone.text.trim(), 'course': course, 'language': language,
        'role': 'student', 'status': 'pending', 'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch(e) { setState(() => error = e.message ?? e.code); }
      catch(e) { setState(() => error = e.toString()); }
    finally { if(mounted) setState(() => busy = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Student registration')), body: ListView(padding: const EdgeInsets.all(20), children: [
    TextField(controller: name, decoration: const InputDecoration(labelText: 'Full name')),
    const SizedBox(height: 12), TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
    const SizedBox(height: 12), TextField(controller: phone, decoration: const InputDecoration(labelText: 'Phone / WhatsApp')),
    const SizedBox(height: 12), TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password (min. 6 characters)')),
    const SizedBox(height: 12), DropdownButtonFormField<String>(value: course, decoration: const InputDecoration(labelText: 'Course'), items: courses.map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(), onChanged:(v)=>setState(()=>course=v!)),
    const SizedBox(height: 12), DropdownButtonFormField<String>(value: language, decoration: const InputDecoration(labelText: 'Preferred language'), items: ['English','Pashto','Dari'].map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(), onChanged:(v)=>setState(()=>language=v!)),
    if(error!=null) Padding(padding: const EdgeInsets.all(8), child: Text(error!,style: const TextStyle(color:Colors.red))),
    const SizedBox(height: 18), FilledButton(onPressed: busy?null:register, child: Text(busy?'Creating...':'Register')),
  ]));
}

class PendingPage extends StatelessWidget {
  final String name;
  const PendingPage({super.key, required this.name});
  @override Widget build(BuildContext context) => Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.hourglass_top, size: 64, color: brandGold),
    Text('Welcome, $name', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const SizedBox(height: 10), const Text('Your registration is waiting for administrator approval. Please check again later.', textAlign: TextAlign.center),
    const SizedBox(height: 18), OutlinedButton(onPressed: ()=>FirebaseAuth.instance.signOut(), child: const Text('Sign out')),
  ]))));
}

class ProfileRepairPage extends StatelessWidget {
  const ProfileRepairPage({super.key});
  @override Widget build(BuildContext context) => Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Text('Student profile not found. Please sign out and register again.'),
    TextButton(onPressed: ()=>FirebaseAuth.instance.signOut(), child: const Text('Sign out')),
  ])));
}

class HomePage extends StatefulWidget {
  final bool isAdmin; final String userName, course;
  const HomePage({super.key, required this.isAdmin, required this.userName, required this.course});
  @override State<HomePage> createState()=>_HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab = 0;
  @override Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardPage(name: widget.userName, course: widget.course),
      MaterialsPage(course: widget.course, isAdmin: widget.isAdmin),
      CommunityPage(name: widget.userName),
      const ChatPage(),
      if(widget.isAdmin) const AdminPage(),
    ];
    final labels = ['Home','Lessons','Community','Chat', if(widget.isAdmin) 'Admin'];
    final icons = [Icons.home,Icons.menu_book,Icons.groups,Icons.chat, if(widget.isAdmin) Icons.admin_panel_settings];
    return Scaffold(
      appBar: AppBar(title: const Text('IBDA Academy'), actions:[IconButton(onPressed:()=>FirebaseAuth.instance.signOut(), icon:const Icon(Icons.logout), tooltip:'Sign out')]),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected:(i)=>setState(()=>tab=i), destinations: List.generate(labels.length,(i)=>NavigationDestination(icon:Icon(icons[i]),label:labels[i]))),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final String name, course;
  const DashboardPage({super.key,required this.name,required this.course});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[
    Container(padding:const EdgeInsets.all(22), decoration:BoxDecoration(color:brandBlue,borderRadius:BorderRadius.circular(18)), child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('WELCOME TO IBDA ACADEMY',style:TextStyle(color:brandGold,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),Text(name,style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.bold)),
      Text('Your course: $course',style:const TextStyle(color:Colors.white70)),
    ])),
    const SizedBox(height:18), const Text('Our programs',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    ...courses.map((c)=>Card(child:ListTile(leading:const Icon(Icons.school,color:brandGold),title:Text(c),subtitle:Text(c==course?'Your enrolled course':'IBDA Academy program')))),
  ]);
}

class MaterialsPage extends StatelessWidget {
  final String course; final bool isAdmin;
  const MaterialsPage({super.key,required this.course,required this.isAdmin});
  @override Widget build(BuildContext context)=>StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
    stream: FirebaseFirestore.instance.collection('materials').where('course',whereIn:[course,'ALL']).orderBy('createdAt',descending:true).snapshots(),
    builder:(context,s)=>s.hasError?Center(child:Text('Could not load lessons: ${s.error}')):s.hasData?ListView(padding:const EdgeInsets.all(16),children:[
      const Text('Learning materials',style:TextStyle(fontSize:21,fontWeight:FontWeight.bold)),
      if(s.data!.docs.isEmpty) const Padding(padding:EdgeInsets.all(20),child:Text('No materials have been published for this course yet.')),
      ...s.data!.docs.map((d){final x=d.data();return Card(child:ListTile(leading:const Icon(Icons.picture_as_pdf,color:brandBlue),title:Text(x['title']??'Untitled'),subtitle:Text(x['description']??x['course']??''),trailing:const Icon(Icons.open_in_new),onTap:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Add a material URL in Firestore to connect the lesson file.')))));}),
    ]):const Center(child:CircularProgressIndicator()),
  );
}

class CommunityPage extends StatefulWidget {
  final String name;
  const CommunityPage({super.key,required this.name});
  @override State<CommunityPage> createState()=>_CommunityPageState();
}
class _CommunityPageState extends State<CommunityPage>{
  final text=TextEditingController();
  Future<void> post() async {
    final value=text.text.trim(); if(value.isEmpty)return;
    await FirebaseFirestore.instance.collection('posts').add({
      'text':value,'authorName':widget.name,'authorUid':FirebaseAuth.instance.currentUser!.uid,
      'visibility':'public','createdAt':FieldValue.serverTimestamp(),
    }); text.clear();
  }
  @override Widget build(BuildContext context)=>Column(children:[
    Padding(padding:const EdgeInsets.all(12),child:Row(children:[Expanded(child:TextField(controller:text,minLines:1,maxLines:4,decoration:const InputDecoration(hintText:'Share something with the academy...'))),IconButton(onPressed:post,icon:const Icon(Icons.send,color:brandBlue))])),
    Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('posts').orderBy('createdAt',descending:true).limit(60).snapshots(),builder:(context,s)=>s.hasError?Center(child:Text('Community error: ${s.error}')):s.hasData?ListView(children:s.data!.docs.map((d){final p=d.data();return Card(margin:const EdgeInsets.symmetric(horizontal:12,vertical:5),child:ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(p['authorName']??'Student'),subtitle:Padding(padding:const EdgeInsets.only(top:6),child:Text(p['text']??'')));}).toList()):const Center(child:CircularProgressIndicator()))),
  ]);
}

class ChatPage extends StatefulWidget { const ChatPage({super.key}); @override State<ChatPage> createState()=>_ChatPageState(); }
class _ChatPageState extends State<ChatPage>{
  final message=TextEditingController();
  Future<void> send()async{final t=message.text.trim();if(t.isEmpty)return;final u=FirebaseAuth.instance.currentUser!;final profile=await FirebaseFirestore.instance.collection('users').doc(u.uid).get();await FirebaseFirestore.instance.collection('conversations').doc('community').set({'members':[u.uid],'type':'community'},SetOptions(merge:true));await FirebaseFirestore.instance.collection('conversations').doc('community').collection('messages').add({'text':t,'senderUid':u.uid,'senderName':profile.data()?['name']??u.email,'createdAt':FieldValue.serverTimestamp()});message.clear();}
  @override Widget build(BuildContext context)=>Column(children:[
    const Padding(padding:EdgeInsets.all(12),child:Text('Academy community chat',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18))),
    Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('conversations').doc('community').collection('messages').orderBy('createdAt').limit(150).snapshots(),builder:(context,s)=>s.hasData?ListView(children:s.data!.docs.map((d){final m=d.data();return ListTile(title:Text(m['senderName']??'Student'),subtitle:Text(m['text']??''));}).toList()):const Center(child:CircularProgressIndicator()))),
    Padding(padding:const EdgeInsets.all(10),child:Row(children:[Expanded(child:TextField(controller:message,decoration:const InputDecoration(hintText:'Write a message'))),IconButton(onPressed:send,icon:const Icon(Icons.send))])),
  ]);
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});
  @override Widget build(BuildContext context)=>StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:FirebaseFirestore.instance.collection('users').where('status',isEqualTo:'pending').snapshots(),builder:(context,s)=>s.hasData?ListView(padding:const EdgeInsets.all(14),children:[
    const Text('Pending student approvals',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    if(s.data!.docs.isEmpty) const Padding(padding:EdgeInsets.all(18),child:Text('No pending registrations.')),
    ...s.data!.docs.map((d){final u=d.data();return Card(child:ListTile(title:Text(u['name']??'Student'),subtitle:Text('${u['email']??''} • ${u['course']??''}'),trailing:IconButton(icon:const Icon(Icons.check_circle,color:Colors.green),onPressed:()=>d.reference.update({'status':'approved'}))));}),
  ]):const Center(child:CircularProgressIndicator()));
}
