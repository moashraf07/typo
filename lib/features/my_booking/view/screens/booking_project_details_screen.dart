import 'package:flutter/material.dart';
import 'package:real_state_app/core/widgets/network_image.dart';
import 'package:real_state_app/core/widgets/network_video_player.dart';
import '../../model/booking_model.dart';


class BookingProjectDetailsScreen extends StatelessWidget {
  final BookingProject project;

  const BookingProjectDetailsScreen({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              project.reservedBy.isNotEmpty ? "محجوز" : "متاح",
              style: TextStyle(
                color: project.reservedBy.isNotEmpty ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project Header Info
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SafeNetworkImage(
                      imageUrl: project.image,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    project.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on, 
                          size: 16, color: Theme.of(context).iconTheme.color),
                      const SizedBox(width: 4),
                      Expanded(child: Text(project.location)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPropertyInfo(context, 'assets/images/sqft.png', 
                          '${project.areaSqFt}', 'متر مربع'),
                      _buildPropertyInfo(context, 'assets/images/bed.png', 
                          '${project.bedrooms}', 'غرف'),
                      _buildPropertyInfo(context, 'assets/images/bath.png', 
                          '${project.bathrooms}', 'حمامات'),
                      _buildPropertyInfo(context, 'assets/images/kitchen.png', 
                          '1', 'مطبخ'),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),

            // Files Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "ملفات",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (project.pdf != null && project.pdf!.isNotEmpty)
                    SizedBox(
                      height: 100,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildPdfItem(project.pdf!),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const Divider(),

            // Images Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "الصور",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (project.additionalImages.isNotEmpty)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: project.additionalImages.length,
                      itemBuilder: (context, index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SafeNetworkImage(
                            imageUrl: project.additionalImages[index],
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            const Divider(),

                    // Videos Section
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "فيديوهات",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (project.videos.isNotEmpty)
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 1.5,
                              ),
                              itemCount: project.videos.length,
                              itemBuilder: (context, index) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: NetworkVideoPlayer(
                                    videoUrl: project.videos[index],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            
          );
  }

  

  // Future<void> _openPdf(String pdfUrl) async {
  //   String fullUrl = pdfUrl;
  //   if (!pdfUrl.startsWith('http')) {
  //     // Add base URL if needed
  //     fullUrl = 'https://estates.arabcomputeresa.com/storage/$pdfUrl';
  //   }
    
  //   try {
  //     final Uri url = Uri.parse(fullUrl);
  //     if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
  //       throw Exception('Could not launch PDF');
  //     }
  //   } catch (e) {
  //     debugPrint('Error opening PDF: $e');
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('فشل في فتح ملف PDF'),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }
  //   }
  // }

  Widget _buildPropertyInfo(BuildContext context, String iconPath, String value, String label) {
    return Column(
      children: [
        Image.asset(
          iconPath,
          height: 24,
          width: 24,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildPdfItem(String pdfUrl) {
    return InkWell(
      // onTap: () => _openPdf(pdfUrl),
      child: Container(
        height: 90,
        width: 70,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              "PDF",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}