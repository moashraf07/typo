// import 'package:flutter/material.dart';

// class MapSearchScreen extends StatelessWidget {
//   const MapSearchScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           /// --- خلفية الخريطة (Placeholder) ---
//           Container(
//             color: Colors.grey.shade300,
//             child: const Center(
//               child: Text(
//                 "Google Map Placeholder",
//                 style: TextStyle(fontSize: 18, color: Colors.black54),
//               ),
//             ),
//           ),

//           /// --- زر الرجوع + البحث + الفلترة ---
//           SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               child: Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.arrow_back),
//                     onPressed: () {},
//                   ),
//                   Expanded(
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 12),
//                       height: 44,
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(30),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black12,
//                             blurRadius: 5,
//                           ),
//                         ],
//                       ),
//                       child: Row(
//                         children: const [
//                           Icon(Icons.search, color: Colors.grey),
//                           SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               "القاهرة، مصر",
//                               style: TextStyle(fontSize: 14),
//                               textAlign: TextAlign.right,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Container(
//                     height: 44,
//                     width: 44,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black12,
//                           blurRadius: 5,
//                         ),
//                       ],
//                     ),
//                     child: const Icon(Icons.tune, color: Colors.black87),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           /// --- Markers أسعار (Mock) ---
//           Positioned(
//             top: 170,
//             left: 80,
//             child: _priceMarker("\$1,290", isSelected: true),
//           ),
//           Positioned(
//             top: 140,
//             left: 160,
//             child: _priceMarker("\$1,850"),
//           ),
//           Positioned(
//             top: 220,
//             left: 200,
//             child: _priceMarker("\$2,750"),
//           ),
//           Positioned(
//             top: 250,
//             left: 50,
//             child: _priceMarker("\$3,200"),
//           ),

//           /// --- بطاقة أسفل الصفحة ---
//           Align(
//             alignment: Alignment.bottomCenter,
//             child: Container(
//               margin: const EdgeInsets.all(12),
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black12,
//                     blurRadius: 8,
//                     offset: const Offset(0, -2),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Row(
//                     children: [
//                       ClipRRect(
//                         borderRadius: BorderRadius.circular(12),
//                         child: Image.asset(
//                           "assets/images/house1.png", // ضع صورتك هنا
//                           width: 100,
//                           height: 80,
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.end,
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.end,
//                               children: const [
//                                 Icon(Icons.star, color: Colors.orange, size: 18),
//                                 SizedBox(width: 4),
//                                 Text("4.8 (73)",
//                                     style: TextStyle(fontSize: 12)),
//                               ],
//                             ),
//                             const SizedBox(height: 4),
//                             Row(
//                               children: [
//                                 const Text(
//                                   "وحدة كاملة للبيع، شقة\nبوري أورتشاد",
//                                   textAlign: TextAlign.right,
//                                   style: TextStyle(
//                                       fontSize: 14, fontWeight: FontWeight.w500),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 4),

//                             Row(
//                               children: [
//                                 const Text(
//                                   "\$1,290",
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 IconButton(onPressed: (){}, icon: const Icon(Icons.favorite_border),)
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: 8),

//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   Container(
//                     height: 50,
//                     alignment: Alignment.center,
//                     decoration: BoxDecoration(
//                       color: Colors.grey.shade100,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Text(
//                       "شاهد المزيد 72 نتيجة",
//                       style: TextStyle(fontSize: 14),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// Widget خاص بالـ Marker
//   Widget _priceMarker(String price, {bool isSelected = false}) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: isSelected ? Colors.deepPurpleAccent : Colors.white,
//         borderRadius: BorderRadius.circular(30),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black26,
//             blurRadius: 6,
//           ),
//         ],
//       ),
//       child: Text(
//         price,
//         style: TextStyle(
//           color: isSelected ? Colors.white : Colors.black,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }
// }
