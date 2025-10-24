import 'package:flutter/material.dart';
import '../../../../core/theming/colors.dart';
import '../../model/project_model.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final Project project;

  const ProjectDetailsScreen({Key? key, required this.project}) : super(key: key);

  Color _getStatusColor() {
    switch (project.status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'pending_payment':
        return Colors.orange;
      case 'in_progress':
        return ColorsManager.mainBlue;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText() {
    switch (project.status.toLowerCase()) {
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      case 'pending_payment':
        return 'في انتظار الدفع';
      case 'in_progress':
        return 'قيد التنفيذ';
      default:
        return 'قيد الانتظار';
    }
  }

  Widget _buildProgressIndicator() {
    final color = _getStatusColor();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${project.completionPercentage}% مكتمل',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              _getStatusText(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: project.completionPercentage / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: ColorsManager.mainBlue, size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: ColorsManager.mainBlue,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                project.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Hero(
                tag: 'project_${project.id}',
                child: Image.network(
                  project.image.startsWith('http') 
                      ? project.image 
                      : 'https://estates.arabcomputeresa.com/storage/${project.image}',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported, size: 50),
                    );
                  },
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProgressIndicator(),
                  const SizedBox(height: 24),
                  const Text(
                    'تفاصيل المشروع',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    project.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'الموقع',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoItem(
                    Icons.location_on,
                    'العنوان',
                    project.address,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'مواصفات المشروع',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 2.5,
                    children: [
                      _buildInfoItem(
                        Icons.square_foot,
                        'المساحة',
                        '${project.size} متر مربع',
                      ),
                      _buildInfoItem(
                        Icons.king_bed,
                        'غرف النوم',
                        '${project.rooms} غرف',
                      ),
                      _buildInfoItem(
                        Icons.bathtub,
                        'الحمامات',
                        '${project.bathrooms} حمام',
                      ),
                      _buildInfoItem(
                        Icons.garage,
                        'الجراجات',
                        '${project.garages} جراج',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'تاريخ المشروع',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoItem(
                    Icons.calendar_today,
                    'تاريخ البدء',
                    project.createdAt,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoItem(
                    Icons.update,
                    'آخر تحديث',
                    project.updatedAt,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}