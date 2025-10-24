import 'package:flutter/material.dart';
import 'package:real_state_app/features/home/data/models/project_model.dart';

class ProjectNearYourLocationCard extends StatelessWidget {
  final ProjectModel project;
  
  const ProjectNearYourLocationCard({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white30,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          /// الصورة
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              project.image ?? "https://via.placeholder.com/110",
              width: 110,
              height: 110,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(width: 8),

          /// باقي التفاصيل
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// العنوان + السعر
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      project.name ?? "مشروع جديد",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "\$1000",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                /// الموقع
                Row(
                  children: const [
                    Icon(Icons.location_on, size: 18, color: Colors.grey),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        "شارع 2BW، الرياض السعوديه",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                /// المواصفات (مساحة - غرف - حمام - مطبخ)
                // Row(
                //   children: const [
                //     Icon(Icons.square_foot, color: Colors.deepOrange),
                //     SizedBox(width: 4),
                //     Text("2000 sqft"),
                //     SizedBox(width: 16),
                //
                //     Icon(Icons.bed, color: Colors.deepOrange),
                //     SizedBox(width: 4),
                //     Text("4"),
                //     SizedBox(width: 16),
                //
                //     Icon(Icons.bathtub, color: Colors.deepOrange),
                //     SizedBox(width: 4),
                //     Text("3"),
                //     SizedBox(width: 16),
                //
                //     Icon(Icons.restaurant, color: Colors.deepOrange),
                //     SizedBox(width: 4),
                //     Text("1"),
                //   ],
                // ),
                Row(
                  children: [
                    Image.asset("assets/images/sqft.png", height: 20, width: 20,),
                    const SizedBox(width: 4,),
                    Text("2000 sqft", style: TextStyle(color: Colors.black),),
                    const SizedBox(width: 6,),
                    Image.asset("assets/images/chair.png", height: 20, width: 20,),
                    const SizedBox(width: 4,),
                    Text("4", style: TextStyle(color: Colors.black),),
                    const SizedBox(width: 6,),
                    Image.asset("assets/images/kitchen.png", height: 20, width: 20,),
                    const SizedBox(width: 4,),
                    Text("4", style: TextStyle(color: Colors.black),),
                    IconButton(onPressed: (){}, icon: Icon(Icons.favorite_border_outlined, color: Colors.black),),
                    Text("1", style: TextStyle(color: Colors.black),)
                  ],
                )
              ],
            ),
          ),

          /// أيقونة المفضلة
          // const Icon(Icons.favorite_border, color: Colors.black, size: 26),
        ],
      ),
    );
  }
}
