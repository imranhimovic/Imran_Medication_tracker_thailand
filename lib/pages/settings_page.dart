// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:medicine_tracker/pages/settings/profile_page.dart';
// import 'package:medicine_tracker/services/localization_service.dart';
// import 'package:medicine_tracker/widgets/profile_card.dart';
// import 'package:medicine_tracker/widgets/font_size_card.dart';
// import 'package:medicine_tracker/widgets/language_card.dart';
// import 'package:medicine_tracker/app_settings.dart';
//
// class SettingsPage extends StatefulWidget {
//   String name;
//   String age;
//   final bool isCaretaker;
//
//   SettingsPage({
//     required this.name,
//     required this.age,
//     required this.isCaretaker,
//   });
//
//   @override
//   _SettingsPageState createState() => _SettingsPageState();
// }
//
// class _SettingsPageState extends State<SettingsPage> {
//   late String name;
//   late String age;
//
//   @override
//   void initState() {
//     super.initState();
//     name = widget.name;
//     age = widget.age;
//   }
//
//   void updateProfile(String newName, String newAge) {
//     setState(() {
//       name = newName;
//       age = newAge;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final settings = Provider.of<AppSettings>(context);
//     final localizations = AppLocalizations.of(context);
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           localizations?.translate('settings') ?? 'Settings',
//           style: TextStyle(fontSize: settings.textSize),
//         ),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             ProfileCard(
//               name: name,
//               age: age,
//               isCaretaker: widget.isCaretaker,
//               onUpdate: updateProfile, // Pass update function to ProfileCard
//             ),
//             const SizedBox(height: 20),
//             SizedBox(
//               width: double.infinity,
//               child: FontSizeCard(),
//             ),
//             const SizedBox(height: 10),
//             SizedBox(
//               width: double.infinity,
//               child: LanguageCard(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
