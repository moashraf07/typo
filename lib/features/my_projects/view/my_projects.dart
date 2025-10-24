import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/core/helpers/shared_preferences_helper.dart';
import 'package:real_state_app/features/my_projects/view/widgets/my_project_card.dart';
import '../../../core/widgets/themed_widgets.dart';
import '../../../core/theming/colors.dart';
import '../../../core/routing/routes.dart';
import '../cubit/projects_cubit.dart';

class MyProjectsScreen extends StatefulWidget {
  const MyProjectsScreen({super.key});

  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen> {
  String userName = '';
  String? userImage;
  String joinDate = '';

  @override
  void initState() {
    super.initState();
    context.read<ProjectsCubit>().loadProjects();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await SharedPreferencesHelper.getUserData();
      if (userData != null) {
        setState(() {
          userName = userData['name'] ?? 'المستخدم';
          userImage = userData['image'];
          // Format the created_at date
          if (userData['created_at'] != null) {
            final date = DateTime.parse(userData['created_at']);
            final month = _getArabicMonth(date.month);
            joinDate = "عضو منذ $month ${date.year}";
          } else {
            joinDate = "عضو جديد";
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  String _getArabicMonth(int month) {
    const months = [
      'يناير', 'فبراير', 'مارس', 'إبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    return ThemedScaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await context.read<ProjectsCubit>().loadProjects();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // AppBar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: ColorsManager.mainBlue,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                          ),
                          const Expanded(
                            child: Text(
                              "مشاريعي",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 40), // For balance
                        ],
                      ),
                    ],
                  ),
                ),

                // Profile section
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        if (userImage != null && userImage!.isNotEmpty)
                          CircleAvatar(
                            radius: 35,
                            backgroundImage: NetworkImage(
                              userImage!.startsWith('http') 
                                  ? userImage! 
                                  : 'https://estates.arabcomputeresa.com/storage/$userImage'
                            ),
                            onBackgroundImageError: (_, __) {
                              setState(() {
                                userImage = null;
                              });
                            },
                          )
                        else
                          CircleAvatar(
                            radius: 35,
                            backgroundColor: ColorsManager.mainBlue.withOpacity(0.1),
                            child: Icon(
                              Icons.person,
                              size: 40,
                              color: ColorsManager.mainBlue,
                            ),
                          ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userName,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).textTheme.bodyLarge?.color,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                joinDate,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                    )],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // خط فاصل + عنوان "مشاريعي"
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                      bottom: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "مشاريعي",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // عنوان المشاريع
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: BlocBuilder<ProjectsCubit, ProjectState>(
                    builder: (context, state) {
                      final projectCount = state.projects?.length ?? 0;
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "$projectCount مشاريع نشطة",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // المشاريع
                BlocBuilder<ProjectsCubit, ProjectState>(
                  builder: (context, state) {
                    if (state.isLoading) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: ColorsManager.mainBlue,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'جاري تحميل المشاريع...',
                              style: TextStyle(
                                color: Theme.of(context).textTheme.bodyMedium?.color,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    
                    if (state.error != null) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Theme.of(context).colorScheme.error,
                                size: 48,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                state.error!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                  fontSize: 16,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () {
                                  context.read<ProjectsCubit>().loadProjects();
                                },
                                icon: const Icon(Icons.refresh),
                                label: const Text('إعادة المحاولة'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).colorScheme.primary,
                                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (state.projects == null || state.projects!.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ColorsManager.mainBlue.withOpacity(0.1),
                                ),
                                child: Icon(
                                  Icons.folder_open,
                                  size: 50,
                                  color: ColorsManager.mainBlue,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'لا توجد مشاريع حالياً',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).textTheme.bodyLarge?.color,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'ستظهر مشاريعك هنا عندما تبدأ في إنشائها',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: state.projects!.map((project) {
                        print('Debug: Mapping project: id=${project.id}, title=${project.title}, status=${project.status}');
                        
                        Color statusColor;
                        IconData statusIcon;
                        
                        switch (project.status.toLowerCase()) {
                          case 'completed':
                            statusColor = Colors.green;
                            statusIcon = Icons.check_circle;
                            break;
                          case 'cancelled':
                            statusColor = Colors.red;
                            statusIcon = Icons.cancel;
                            break;
                          case 'pending_payment':
                            statusColor = Colors.orange;
                            statusIcon = Icons.warning;
                            break;
                          case 'in_progress':
                            statusColor = ColorsManager.mainBlue;
                            statusIcon = Icons.work;
                            break;
                          default:
                            statusColor = Colors.grey;
                            statusIcon = Icons.help_outline;
                        }

                        final imageUrl = project.image.isNotEmpty 
                            ? project.image.startsWith('http') 
                                ? project.image 
                                : 'https://estates.arabcomputeresa.com/storage/${project.image}'
                            : "assets/images/building.jpg";
                            
                        print('Debug: Project title: ${project.title}');
                        print('Debug: Project image: $imageUrl');
                        print('Debug: Project completion: ${project.completionPercentage}%');
                        
                        return MyProjectCard(
                          projectId: project.id,
                          image: imageUrl,
                          title: project.title,
                          address: project.address,
                          size: "${project.size} متر مربع",
                          baths: project.bathrooms,
                          rooms: project.rooms,
                          garage: project.garages,
                          status: project.status,
                          percent: project.completionPercentage,
                          color: statusColor,
                          icon: statusIcon,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              Routes.myProjectDetailsScreen,
                              arguments: project,
                            );
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
