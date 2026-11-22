import '../helper/helper.dart';
import '../services/service_locator/services_imports.dart';
import 'language_toggle_button.dart';

class CustomAppDrawer extends StatelessWidget {
  const CustomAppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final profileImage = getIt<IUserCache>().getProfileImage();
    return Drawer(
      child: ColoredBox(
        color: AppColors.white,
        child: Column(
          children: [
            SizedBox(height: 40.h),
            profileImage != null
                ? CircleAvatar(
                    radius: 50.r,
                    backgroundImage: FileImage(File(profileImage)),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: Image.asset(AppAssets.appLogo, height: 100),
                  ),
            const Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Divider(height: 32, thickness: 1),
                    LanguageDropdownSection(),
                    Divider(height: 32, thickness: 1),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, color: Colors.grey[600], size: 16),
                  const SizedBox(width: 8),
                  Text(
                    "Version 1.0.0",
                    style: AppTextTheme.captionBold.copyWith(
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
