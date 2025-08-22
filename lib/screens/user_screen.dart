import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import 'login_screen.dart';
import 'user_info_screen.dart';
import 'add_story_screen.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  late Future<void> _fetchUser;

  @override
  void initState() {
    super.initState();
    _fetchUser = context.read<UserProvider>().fetchUsers();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ của tôi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder(
        future: _fetchUser,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text("Lỗi: ${snapshot.error}",
                    style: const TextStyle(color: Colors.red)));
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.blue[100],
                    backgroundImage: userProvider.currentUser?.avatarUrl !=
                                null &&
                            userProvider.currentUser!.avatarUrl.isNotEmpty &&
                            userProvider.currentUser!.avatarUrl
                                .startsWith('http')
                        ? NetworkImage(userProvider.currentUser!.avatarUrl)
                        : null,
                    child: userProvider.currentUser?.avatarUrl == null ||
                            userProvider.currentUser!.avatarUrl.isEmpty ||
                            !userProvider.currentUser!.avatarUrl
                                .startsWith('http')
                        ? const Icon(Icons.person, size: 50, color: Colors.blue)
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    userProvider.currentUser?.fullName ?? 'Người dùng',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 80),
                  Expanded(
                    child: ListView(
                      children: [
                        _buildMenuItem(Icons.person, 'Thông tin cá nhân',
                            context, userProvider),
                        _buildMenuItem(
                            Icons.edit, 'Đăng truyện', context, userProvider),
                        _buildMenuItem(Icons.water_drop, 'Đổi màu nền', context,
                            themeProvider),
                        _buildMenuItem(
                            Icons.logout, 'Đăng xuất', context, userProvider),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuItem(
      IconData icon, String title, BuildContext context, dynamic provider) {
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;
    final Color textColor = isDarkMode ? Colors.white : Colors.black;
    final Color iconColor =
        isDarkMode ? Colors.blue : Theme.of(context).primaryColor;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Theme.of(context).primaryColor),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(
          title,
          style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold), // ✅ Chữ thay đổi theo theme
        ),
        trailing: title == 'Đổi màu nền'
            ? Icon(
                isDarkMode ? Icons.dark_mode : Icons.wb_sunny,
                color: isDarkMode ? Colors.yellow[600] : Colors.orangeAccent,
                size: 26, // ✅ Kích thước lớn hơn để dễ nhận diện
              )
            : const Icon(Icons.arrow_forward_ios),
        onTap: () {
          if (title == 'Đổi màu nền') {
            Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
          }
          if (title == 'Đăng xuất') {
            _showLogoutDialog(context);
          }
          if (title == 'Thông tin cá nhân' && provider is UserProvider) {
            if (provider.currentUser != null) {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const UserInfoScreen()));
            }
          }
          if (title == 'Đăng truyện') {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const AddStoryScreen()));
          }
        },
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Đăng xuất',
              style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text('Bạn có muốn đăng xuất không?'),
          actions: [
            TextButton(
                child: const Text('Không'),
                onPressed: () => Navigator.of(context).pop()),
            TextButton(
              child: const Text('Có'),
              onPressed: () {
                Provider.of<AuthProvider>(context, listen: false).logout();
                Navigator.of(context).pop();
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (context) => const LoginPage()));
              },
            ),
          ],
        );
      },
    );
  }
}
