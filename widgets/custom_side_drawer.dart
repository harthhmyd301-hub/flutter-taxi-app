import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart' as user;
import '../providers/map_provider.dart';
import '../providers/user_provider.dart';
import '../screens/login_signup_screen.dart';
import '../screens/map_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/trips_screen.dart';
import '../theme.dart';

class CustomSideDrawer extends StatelessWidget {
  const CustomSideDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final MapProvider mapProvider =
        Provider.of<MapProvider>(context, listen: false);
    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final user.User? loggedUser = userProvider.loggedUser;

    return Drawer(
      backgroundColor: kWhite,
      child: Column(
        children: [
          // رأس القائمة
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),
            decoration: const BoxDecoration(
              color: kBlack,
              border: Border(
                bottom: BorderSide(color: kYellow, width: 1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: kYellow, width: 1.5),
                    color: kDarkGrey,
                  ),
                  child: const Icon(Icons.person, color: kYellow, size: 34),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loggedUser?.username ?? 'مستخدم',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loggedUser?.email ?? '',
                        style: const TextStyle(
                          color: kGrey,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // اسم التطبيق
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'تكسي الطارمية',
              style: TextStyle(
                color: kYellow.withOpacity(0.6),
                fontSize: 12,
                letterSpacing: 2,
              ),
            ),
          ),

          const Divider(color: Colors.black12, height: 1),
          const SizedBox(height: 8),

          // عناصر القائمة
          _buildTile(
            context: context,
            title: 'الرئيسية',
            icon: Icons.home_rounded,
            onTap: () => Navigator.of(context).pushNamed(MapScreen.route),
          ),
          _buildTile(
            context: context,
            title: 'رحلاتي',
            icon: Icons.history_rounded,
            onTap: () => Navigator.of(context).pushNamed(TripsScreen.route),
          ),
          _buildTile(
            context: context,
            title: 'الملف الشخصي',
            icon: Icons.person_rounded,
            onTap: () => Navigator.of(context).pushNamed(ProfileScreen.route),
          ),

          const Spacer(),
          const Divider(color: Colors.black12),

          // تسجيل الخروج
          _buildTile(
            context: context,
            title: 'تسجيل الخروج',
            icon: Icons.logout,
            color: Colors.redAccent,
            onTap: () {
              mapProvider.stopListenToPositionStream();
              userProvider.clearUser();
              Navigator.of(context).pushNamedAndRemoveUntil(
                LoginSignupScreen.route,
                (Route<dynamic> route) => false,
              );
              FirebaseAuth.instance.signOut();
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTile({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? kYellow, size: 22),
      title: Text(
        title,
        style: TextStyle(
          color: color ?? Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      hoverColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }
}
