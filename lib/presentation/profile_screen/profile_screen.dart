import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/edit_profile_modal_widget.dart';
import './widgets/notification_preferences_widget.dart';
import './widgets/profile_header_widget.dart';
import './widgets/profile_section_widget.dart';
import './widgets/storage_management_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _currentBottomNavIndex = 3; // Profile tab active
  bool _isLoading = true;

  // Real user data
  Map<String, dynamic>? _userData;
  List<Map<String, dynamic>> _prayerRequests = [];

  // Notification preferences (stored locally for now)
  Map<String, bool> _notificationPreferences = {
    "livestreams": true,
    "sermons": true,
    "announcements": true,
    "devotionals": false,
    "magazines": true,
    "prayer_requests": true,
    "testimonies": false,
    "app_updates": true,
    "security": true,
  };

  // Storage data (mock for now - could be calculated from actual data)
  Map<String, dynamic> _storageData = {
    "totalUsed": 69.6,
    "totalAvailable": 1000.0,
    "sermons": 45.2,
    "images": 12.8,
    "appData": 3.5,
    "temp": 8.1,
  };

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    try {
      // Load user profile
      final userProfile = await UserService.instance.getCurrentUserProfile();
      
      // Load prayer requests
      final prayerRequests = await PrayerService.instance.getUserPrayerRequests();

      setState(() {
        _userData = userProfile;
        _prayerRequests = prayerRequests;
      });
    } catch (e) {
      print('Error loading user data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _currentBottomNavIndex = index;
    });
  }

  void _showEditProfileModal() {
    if (_userData == null) return;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditProfileModalWidget(
        userData: _userData!,
        onSave: (updatedData) async {
          try {
            await UserService.instance.updateUserProfile(
              fullName: updatedData['full_name'] ?? updatedData['name'],
              phone: updatedData['phone'],
              avatarUrl: updatedData['avatar_url'] ?? updatedData['profileImage'],
            );
            
            await _loadUserData(); // Reload data
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Profile updated successfully"),
                backgroundColor: AppTheme.lightTheme.colorScheme.primary,
              ),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Failed to update profile: ${e.toString()}"),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
      ),
    );
  }

  void _showNotificationPreferences() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NotificationPreferencesWidget(
        preferences: _notificationPreferences,
        onPreferencesChanged: (preferences) {
          setState(() {
            _notificationPreferences = preferences;
          });
        },
      ),
    );
  }

  void _showStorageManagement() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StorageManagementWidget(
        storageData: _storageData,
        onCleanupPressed: () {
          setState(() {
            _storageData["temp"] = 0.0;
            _storageData["totalUsed"] =
                (_storageData["totalUsed"] as double) - 8.1;
          });
        },
      ),
    );
  }

  void _showPrayerRequests() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildPrayerRequestsModal(),
    );
  }

  void _showTestimonySharing() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildTestimonySharingModal(),
    );
  }

  void _showMemberDirectory() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Member Directory - Coming Soon"),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  void _showHelpCenter() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Help Center - Coming Soon"),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  void _contactChurch() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Contact Church - Opening phone dialer..."),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  void _showAppFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("App Feedback - Coming Soon"),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  void _showThemePreferences() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Theme Preferences"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text("Light Theme"),
              leading: Radio<String>(
                value: "light",
                groupValue: "light",
                onChanged: (value) {},
              ),
            ),
            ListTile(
              title: Text("Dark Theme"),
              leading: Radio<String>(
                value: "dark",
                groupValue: "light",
                onChanged: (value) {},
              ),
            ),
            ListTile(
              title: Text("System Default"),
              leading: Radio<String>(
                value: "system",
                groupValue: "light",
                onChanged: (value) {},
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Theme updated successfully"),
                  backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                ),
              );
            },
            child: Text("Save"),
          ),
        ],
      ),
    );
  }

  void _showDownloadQualitySettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Download Quality"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text("High Quality"),
              subtitle: Text("Best quality, larger file size"),
              leading: Radio<String>(
                value: "high",
                groupValue: "medium",
                onChanged: (value) {},
              ),
            ),
            ListTile(
              title: Text("Medium Quality"),
              subtitle: Text("Good quality, moderate file size"),
              leading: Radio<String>(
                value: "medium",
                groupValue: "medium",
                onChanged: (value) {},
              ),
            ),
            ListTile(
              title: Text("Low Quality"),
              subtitle: Text("Lower quality, smaller file size"),
              leading: Radio<String>(
                value: "low",
                groupValue: "medium",
                onChanged: (value) {},
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Download quality updated"),
                  backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                ),
              );
            },
            child: Text("Save"),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Logout"),
        content: Text("Are you sure you want to logout from your account?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login-screen',
                (route) => false,
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: Text("Logout"),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete Account"),
        content: Text(
          "This action cannot be undone. All your data will be permanently deleted. Are you sure you want to delete your account?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Account deletion request submitted"),
                  backgroundColor: AppTheme.lightTheme.colorScheme.error,
                ),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
              SizedBox(height: 2.h),
              Text(
                'Loading profile...',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_userData == null) {
      return Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 10.w,
                color: Colors.red,
              ),
              SizedBox(height: 2.h),
              Text(
                'Failed to load profile',
                style: AppTheme.lightTheme.textTheme.bodyLarge,
              ),
              SizedBox(height: 2.h),
              ElevatedButton(
                onPressed: _loadUserData,
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            ProfileHeaderWidget(
              userData: _userData!,
              onEditPressed: _showEditProfileModal,
            ),
            SizedBox(height: 2.h),
            // Account Section
            ProfileSectionWidget(
              title: "Account",
              options: [
                ProfileOptionItem(
                  title: "Edit Profile",
                  subtitle: "Update your personal information",
                  iconName: "person",
                  onTap: _showEditProfileModal,
                ),
                ProfileOptionItem(
                  title: "Change Password",
                  subtitle: "Update your account password",
                  iconName: "lock",
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Change Password - Coming Soon"),
                        backgroundColor:
                            AppTheme.lightTheme.colorScheme.primary,
                      ),
                    );
                  },
                ),
                ProfileOptionItem(
                  title: "Notification Preferences",
                  subtitle: "Manage your notification settings",
                  iconName: "notifications",
                  onTap: _showNotificationPreferences,
                ),
              ],
            ),
            // Church Section
            ProfileSectionWidget(
              title: "Church",
              options: [
                ProfileOptionItem(
                  title: "Prayer Requests",
                  subtitle: "View and manage your prayer requests",
                  iconName: "favorite",
                  onTap: _showPrayerRequests,
                  trailing: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${_prayerRequests.length}",
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  showChevron: false,
                ),
                ProfileOptionItem(
                  title: "Testimony Sharing",
                  subtitle: "Share your testimonies with the community",
                  iconName: "star",
                  onTap: _showTestimonySharing,
                ),
                ProfileOptionItem(
                  title: "Member Directory",
                  subtitle: "Connect with other church members",
                  iconName: "people",
                  onTap: _showMemberDirectory,
                ),
              ],
            ),
            // App Settings Section
            ProfileSectionWidget(
              title: "App Settings",
              options: [
                ProfileOptionItem(
                  title: "Download Quality",
                  subtitle: "Set quality for sermon downloads",
                  iconName: "high_quality",
                  onTap: _showDownloadQualitySettings,
                ),
                ProfileOptionItem(
                  title: "Offline Storage",
                  subtitle: "Manage downloaded content",
                  iconName: "storage",
                  onTap: _showStorageManagement,
                  trailing: Text(
                    "${_storageData["totalUsed"].toStringAsFixed(1)} MB",
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  showChevron: false,
                ),
                ProfileOptionItem(
                  title: "Theme Preferences",
                  subtitle: "Choose your preferred app theme",
                  iconName: "palette",
                  onTap: _showThemePreferences,
                ),
              ],
            ),
            // Support Section
            ProfileSectionWidget(
              title: "Support",
              options: [
                ProfileOptionItem(
                  title: "Help Center",
                  subtitle: "Get help and support",
                  iconName: "help",
                  onTap: _showHelpCenter,
                ),
                ProfileOptionItem(
                  title: "Contact Church",
                  subtitle: "Reach out to church leadership",
                  iconName: "phone",
                  onTap: _contactChurch,
                ),
                ProfileOptionItem(
                  title: "App Feedback",
                  subtitle: "Share your feedback about the app",
                  iconName: "feedback",
                  onTap: _showAppFeedback,
                ),
              ],
            ),
            SizedBox(height: 2.h),
            // Logout and Delete Account
            Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _showLogoutDialog,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        side: BorderSide(
                          color: AppTheme.lightTheme.colorScheme.error,
                        ),
                      ),
                      child: Text(
                        "Logout",
                        style:
                            AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  TextButton(
                    onPressed: _showDeleteAccountDialog,
                    child: Text(
                      "Delete Account",
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.error,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.h),
            // Footer Information
            Container(
              padding: EdgeInsets.all(4.w),
              child: Column(
                children: [
                  Text(
                    "MCCI Connect v1.0.0",
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.6),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text("Privacy Policy - Coming Soon")),
                          );
                        },
                        child: Text(
                          "Privacy Policy",
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.primary,
                          ),
                        ),
                      ),
                      Text(
                        " • ",
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content:
                                    Text("Terms of Service - Coming Soon")),
                          );
                        },
                        child: Text(
                          "Terms of Service",
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h), // Bottom padding for navigation
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomBar.main(
        currentIndex: _currentBottomNavIndex,
        onTap: _onBottomNavTapped,
      ),
    );
  }

  Widget _buildPrayerRequestsModal() {
    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: CustomIconWidget(
                    iconName: 'arrow_back',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 6.w,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  "My Prayer Requests",
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                GestureDetector(
                  onTap: () {
                    // Add new prayer request
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text("Add Prayer Request - Coming Soon")),
                    );
                  },
                  child: CustomIconWidget(
                    iconName: 'add',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 6.w,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(4.w),
              itemCount: _prayerRequests.length,
              itemBuilder: (context, index) {
                final request = _prayerRequests[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 2.h),
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              request["title"] as String,
                              style: AppTheme.lightTheme.textTheme.titleMedium
                                  ?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 2.w, vertical: 0.5.h),
                            decoration: BoxDecoration(
                              color: request["status"] == "Active"
                                  ? AppTheme.lightTheme.colorScheme.primary
                                      .withValues(alpha: 0.1)
                                  : Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              request["status"] as String,
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: request["status"] == "Active"
                                    ? AppTheme.lightTheme.colorScheme.primary
                                    : Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        request["description"] as String,
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'favorite',
                            color: AppTheme.lightTheme.colorScheme.error,
                            size: 4.w,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            "${request["prayerCount"]} prayers",
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          Spacer(),
                          Text(
                            request["dateSubmitted"] as String,
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestimonySharingModal() {
    final TextEditingController _testimonyController = TextEditingController();

    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: CustomIconWidget(
                    iconName: 'arrow_back',
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                    size: 6.w,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  "Share Testimony",
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                GestureDetector(
                  onTap: () {
                    if (_testimonyController.text.trim().isNotEmpty) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Testimony shared successfully!"),
                          backgroundColor:
                              AppTheme.lightTheme.colorScheme.primary,
                        ),
                      );
                    }
                  },
                  child: Text(
                    "Share",
                    style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Share your testimony with the MCCI community",
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.7),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Expanded(
                    child: TextFormField(
                      controller: _testimonyController,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: InputDecoration(
                        hintText: "Write your testimony here...",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: EdgeInsets.all(4.w),
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content:
                                    Text("Photo attachment - Coming Soon")),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: CustomIconWidget(
                            iconName: 'photo_camera',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 6.w,
                          ),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        "Add Photo",
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                    ],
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
