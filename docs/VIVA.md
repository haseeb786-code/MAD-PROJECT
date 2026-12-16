# ASD Care Companion — SE4192 Viva Guide

**Purpose:** preparation only; this is not one of the three required submission items.

## 1. One-minute introduction (Roman Urdu)
Assalam-o-Alaikum. Hamara semester project ASD Care Companion aik standalone Flutter Android app hai. Is ka maqsad caregivers ko daily routines aur therapy-related activities organize karne, observations record karne aur weekly completion monitor karne mein help karna hai. Ye clinical diagnosis ya medical advice nahi deti. App local SQLite database use karti hai, Provider se UI aur data state manage hoti hai, aur Open Library REST API book resources fetch karti hai. Hum ne forms, validation, multiple screens, asynchronous programming aur dynamic charts implement kiye hain.

## 2. Demonstration sequence
1. App launch -> demo caregiver nickname enter (blank input should be rejected).
2. Dashboard -> load synthetic sample records.
3. Plan -> choose date, add Routine or Therapy activity, mark it complete.
4. Edit record or delete the example with confirmation.
5. Journal -> create descriptive observation; select mood and save.
6. Progress -> show seven-day activity completion and observation count.
7. Settings -> open educational resources; explain online loading/error/fallback.
8. If time permits, request a reminder for a future activity; explain that Android inexact alarms may arrive late.
9. Close and reopen app -> demonstrate data persists.
10. Explain your actual review, practice and contributions honestly; do not claim AI-generated work as independently written.

## 3. Code map

| File | What it does |
|---|---|
| lib/main.dart | App entrypoint, MaterialApp, theme, Provider and profile gate |
| lib/ui/screens.dart | Onboarding, dashboard, daily plan, editors, journal, progress, resources and settings |
| lib/data/store.dart | Activity/Observation models, CareRepository contract, SQLite implementation, CareState |
| lib/data/resources.dart | HTTP GET, JSON response parsing, timeout, fallback records |
| lib/data/reminders.dart | Android local notifications, scheduling, cancellation, permission |
| test/ | Unit and widget tests |
| integration_test/ | Android integration tests |

## 4. Important viva questions

**Q: Flutter aur Dart mein difference?**  
Flutter UI toolkit/framework hai; Dart programming language hai jo app ki logic aur UI banane mein use hoti hai.

**Q: StatelessWidget vs StatefulWidget?**  
Stateless widget khud mutable state manage nahi karta. StatefulWidget apni changing state handle karta hai, jaise selected date, tab aur text editor.

**Q: Provider kyun use kiya?**  
Multiple screens ko shared data chahiye. CareState ChangeNotifier extend karti hai. Jab database update ho, notifyListeners() subscribed widgets ko rebuild karwata hai.

**Q: context.watch aur context.read mein difference?**  
watch data observe karta hai aur widget rebuild karta hai; read state ko access karta hai bina changes subscribe kiye, usually event handlers mein.

**Q: SQLite kya hai?**  
Local relational database. Data app close hone ke baad bhi device par save rehta hai. Tables activities, observations aur settings hain.

**Q: Primary key kya hai?**  
Unique identifier. Activity aur observation ka integer id unique hai, jab ke settings ka key unique hai.

**Q: Async/await kya kartay hain?**  
Async function Future return karta hai; await asynchronous result ka wait karta hai without blocking the UI thread. SQLite aur HTTP operations mein use hota hai.

**Q: REST API kya hai aur konsa endpoint hai?**  
HTTP-based service. ResourceService public Open Library /search.json endpoint ko GET request bhejti hai, q=autism caregivers, limit=12 aur fields=title,author_name parameters ke saath.

**Q: Network fail ho to kya hota hai?**  
FutureBuilder error state show karta hai, offline suggestions aur retry button dikhata hai. Core local data functions internet ke baghair kaam kar sakte hain.

**Q: App mein authentication hai?**  
Production authentication nahi, sirf demo nickname profile local database mein store hai. Real patient data use nahi karna.

**Q: Form validation kaise ho rahi hai?**  
Form, GlobalKey<FormState> aur TextFormField validator. Empty required fields reject hotay hain. Length limits bhi use ki gayi hain.

**Q: Navigation kaise manage hoti hai?**  
NavigationBar primary tabs select karti hai; IndexedStack screens ko preserve karta hai. Navigator.push editor/settings/resources routes open karta hai; Navigator.pop wapas lata hai.

**Q: Progress formula?**  
Completed activities / total planned activities. Example: 2 out of 4 = 50%. Agar total zero ho to ratio zero return hota hai, division by zero nahi.

**Q: Which forms of testing?**  
Unit tests isolated model/state/API logic; widget test UI input validation/navigation; integration tests actual Android behavior and SQLite access. Mention only outcomes evidenced in the report.

**Q: Local notification push notification se kaise different hai?**  
Local notifications device par schedule hoti hain; push usually server se network through deliver hoti hai. Here future date/time se local notification request hoti hai. Android permission aur inexact scheduling limitations apply.

**Q: Is it a simple CRUD app?**  
CRUD activities aur journal ke liye hai, lekin app validation, date filtering, reactive state, weekly completion calculations, asynchronous REST integration, offline persistence aur device reminders bhi demonstrate karti hai.

**Q: Future improvements?**  
Stronger accessibility, encrypted storage, additional device testing, better notification scheduling and broader failure handling.

## 5. Honest contribution statement
Two students are identified in the private submission report. The team-size exception is pending. AI assistance produced code and documentation. Each student should personally review the source and demonstrate the modules they actually understand and tested. Do not invent independent contributions or claim a pending exception has been approved.
