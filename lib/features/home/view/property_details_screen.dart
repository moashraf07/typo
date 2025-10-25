import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/video_player_screen.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../core/theming/cubit/theme_cubit.dart';
import '../../../core/widgets/themed_widgets.dart';
import '../../../core/routing/routes.dart';
import '../../../features/chat/view/chat_detail_screen.dart';
import '../../../features/chat/data/models/chat_user_model.dart';
import '../../../features/chat/cubit/chat_cubit.dart';
import '../data/models/project_details_model.dart';

class PropertyDetailsScreen extends StatelessWidget {
  final ProjectDetails project;

  const PropertyDetailsScreen({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context) {
    final PageController controller = PageController();
    final isDark = context.watch<ThemeCubit>().state.isDark;

    return ThemedScaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- الصور ----------
            Stack(
              children: [
                SizedBox(
                  height: 280,
                  child: PageView.builder(
                    controller: controller,
                    itemCount: project.allImages.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            project.allImages[index],
                            height: 280,
                            width: MediaQuery.of(context).size.width - 16,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 280,
                                width: MediaQuery.of(context).size.width - 16,
                                color: isDark ? Colors.grey[800] : Colors.grey[200],
                                child: Icon(Icons.error, color: Theme.of(context).iconTheme.color),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SmoothPageIndicator(
                      controller: controller,
                      count: project.allImages.length,
                      effect: const ExpandingDotsEffect(
                        activeDotColor: Colors.white,
                        dotColor: Colors.white54,
                        dotHeight: 8,
                        dotWidth: 8,
                        spacing: 6,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  left: 16,
                  child: CircleAvatar(
                    backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  right: 16,
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                        child: IconButton(
                          icon: Icon(Icons.share, color: Theme.of(context).iconTheme.color),
                          onPressed: () {},
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                        child: IconButton(
                          icon: Icon(Icons.favorite_border, color: Theme.of(context).iconTheme.color),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ---------- العنوان ----------
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Text(
                    project.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const Spacer(),
                  if (project.safetyRating > 0) ...[
                    const Icon(Icons.star, color: Colors.orange),
                    const SizedBox(width: 4),
                    Text("${project.safetyRating}.0"),
                  ],
                ],
              ),
            ),

            // ---------- الموقع ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                project.location,
                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
              ),
            ),

            const SizedBox(height: 16),

            // ---------- الخصائص ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildFeature(context, Icons.aspect_ratio, "${project.areaSqFt}", "قدم مربع"),
                      _buildFeature(context, Icons.bed, "${project.bedrooms}", "غرف نوم"),
                      _buildFeature(context, Icons.bathtub, "${project.bathrooms}", "حمامات"),
                      _buildFeature(context, Icons.verified, "${project.safetyRating}", "رتبة السلامة"),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'المرافق',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  if (project.services.isNotEmpty)
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: project.services
                          .map((service) => _buildFeature(
                                context,
                                Icons.check_circle,
                                "",
                                service.name,
                              ))
                          .toList(),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ---------- الفيديوهات ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الفيديوهات',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  project.videos.isEmpty
                      ? Container(
                          width: double.infinity,
                          height: 150,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[800] : Colors.grey[200],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(child: Text('لا توجد فيديوهات')),
                        )
                      : SizedBox(
                          height: 150,
                          child: ListView.builder(
                            shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            itemCount: project.videos.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => VideoPlayerScreen(
                                        videoUrl: project.videos[index],
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 220,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    color: isDark ? Colors.grey[800] : Colors.grey[200],
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Center(
                                    child: Icon(Icons.play_circle_fill, size: 60, color: Colors.pink),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ---------- الوصف والخريطة ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "العنوان",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    project.description,
                    style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
                  ),
                  if (project.details.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      project.details,
                      style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
                    ),
                  ],
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      "https://maps.gstatic.com/tactile/basepage/pegman_sherlock.png",
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ---------- السعر وزر المحادثة ----------
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black26 : Colors.black12,
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      "السعر الإجمالي\n\$${project.price}",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ElevatedButton(
                      onPressed: () {
                        final adminUser = ChatUser(
                          id: 1,
                          name: "خدمه عملاء شركة البرج",
                          email: "admin@example.com",
                          role: "admin",
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                          isVerified: true,
                        );

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BlocProvider.value(
                              value: context.read<ChatCubit>(),
                              child: ChatDetailScreen(
                                user: adminUser,
                                initialMessage: "أستفسر عن المشروع رقم #${project.id} (${project.name})",
                              ),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(context).colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "محادثة",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFeature(BuildContext context, IconData icon, String value, String label) {
    final isDark = context.watch<ThemeCubit>().state.isDark;

    return Container(
      width: 90,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isDark ? Colors.grey[800] : Colors.grey[100],
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(1, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
          if (value.isNotEmpty)
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
