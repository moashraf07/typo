import 'package:flutter/material.dart';
import 'package:real_state_app/features/projects_near_your_location/view/widgets/project_near_your_location_card.dart';

class ProjectsNearYourLocationScreen extends StatelessWidget {
  const ProjectsNearYourLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back),
        ),
        title: Text(
          'المشروعات القريبة منك',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Text(
          'تم نقل هذه الميزة إلى الشاشة الرئيسية',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }
}
