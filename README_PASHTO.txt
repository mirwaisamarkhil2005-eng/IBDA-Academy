IBDA ACADEMY — Flutter source project

Firebase project:
  projectId: ibda-academy-71915
  Android package: com.ibda.academy

په دې نسخه کې:
- Firebase Authentication د Email/Password له لارې
- د زده کوونکي ثبت نام او د مدیر تر تایید پورې pending حالت
- د مدیر د pending زده کوونکو د منلو صفحه
- د کورسونو مواد د Firestore څخه لوستل
- د ټولنې پوسټونه جوړول او لوستل
- د ټولنې عمومي چټ

د APK جوړولو لپاره:
1) Flutter SDK او Android SDK ته اړتیا ده.
2) په فولډر کې flutter pub get اجرا کړئ.
3) flutter run د ازموینې لپاره.
4) flutter build apk --release د APK لپاره.
5) د مدیر حساب جوړ کړئ، بیا په Firestore users/{UID} کې role=admin او status=approved وټاکئ.

مهم محدودیتونه:
- دا د MVP پراختیایي نسخه ده، نه بشپړ تولیدي سیستم.
- د موادو فایل upload/download، د انفرادي چټ، likes/comments، push notifications،
  د پروفایل مدیریت، فیس/حاضري/امتحان ماډیولونه لا نه دي بشپړ شوي.
- د Firestore امنیت Rules باید د دې نسخې د ټولنې چټ او پوسټونو له جوړښت سره سم بیاکتنه او ازموینه شي.
- تر اوسه APK نه دی compile شوی او په وسیله نه دی ازمویل شوی.
