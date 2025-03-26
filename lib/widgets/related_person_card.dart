// import 'package:flutter/material.dart';
//
// class RelatedPersonCard extends StatelessWidget {
//   final bool isCaretaker;
//   final List<Map<String, String>> relatedPersons;
//
//   const RelatedPersonCard({
//     required this.isCaretaker,
//     required this.relatedPersons,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     double scaleFactor = 1.25;  // Adjust this value to scale the content
//
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12.0),
//       ),
//       elevation: 4,
//       child: Padding(
//         padding: EdgeInsets.all(16.0 * scaleFactor), // Scale padding
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Title based on user role
//             Text(
//               isCaretaker ? 'Your Elderly' : 'Your Caretakers',
//               style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20 * scaleFactor),
//             ),
//             const SizedBox(height: 10),
//
//             // Ensure list items do not exceed width
//             Column(
//               children: relatedPersons.map((person) => _buildProfileCard(context, person, scaleFactor)).toList(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildProfileCard(BuildContext context, Map<String, String> person, double scaleFactor) {
//     return Card(
//       margin: EdgeInsets.only(bottom: 8.0 * scaleFactor), // Scale margin
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12.0),
//       ),
//       elevation: 2,
//       child: Padding(
//         padding: EdgeInsets.all(16.0 * scaleFactor), // Scale padding
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Icon(Icons.person, size: 40 * scaleFactor), // Scale icon size
//             SizedBox(width: 12 * scaleFactor), // Scale space between icon and text
//
//             // Ensure Text does not overflow
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     person['name'] ?? 'Unknown',
//                     style: Theme.of(context).textTheme.bodyLarge?.copyWith(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16 * scaleFactor, // Scale font size for name
//                     ),
//                     overflow: TextOverflow.ellipsis, // Prevent overflow
//                   ),
//                   SizedBox(height: 4 * scaleFactor),
//                   Text(
//                     "Age: ${person['age'] ?? 'N/A'} | Gender: ${person['gender'] ?? 'N/A'}",
//                     style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                       fontSize: 14 * scaleFactor, // Scale font size for age/gender
//                     ),
//                     overflow: TextOverflow.ellipsis, // Prevent overflow
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
