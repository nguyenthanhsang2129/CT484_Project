import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import 'edit_user_info_screen.dart';

class UserInfoScreen extends StatelessWidget {
  const UserInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;
    Color textColor = isDarkMode ? Colors.white : Colors.black;
    Color backgroundColor = isDarkMode ? Colors.black : Colors.white;
    Color cardColor = isDarkMode ? Colors.grey[900]! : Colors.white;
    Color borderColor = isDarkMode ? Colors.grey[700]! : Colors.grey;

    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Thông tin cá nhân',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditUserInfoScreen(
                    userId: userProvider.id,
                    name: userProvider.name,
                    email: userProvider.email,
                    phone: userProvider.phone,
                    address: userProvider.address,
                    avatarUrl: userProvider.avatarUrl,
                  ),
                ),
              );

              if (result != null) {
                userProvider.updateUserInfo(
                  result['name'],
                  result['email'],
                  result['phone'],
                  result['address'],
                  result['avatarUrl'],
                );
              }
            },
          ),
        ],
      ),
      body: Container(
        color: backgroundColor,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundImage: userProvider.avatarUrl.isNotEmpty &&
                        userProvider.avatarUrl.startsWith('http')
                    ? NetworkImage(userProvider.avatarUrl)
                    : null,
                child: userProvider.avatarUrl.isEmpty ||
                        !userProvider.avatarUrl.startsWith('http')
                    ? const Icon(Icons.person, size: 50, color: Colors.blue)
                    : null,
              ),
            ),
            const SizedBox(height: 20),
            _buildInfoField('Họ và tên', userProvider.name, textColor,
                cardColor, borderColor),
            _buildInfoField(
                'Email', userProvider.email, textColor, cardColor, borderColor),
            _buildInfoField('Số điện thoại', userProvider.phone, textColor,
                cardColor, borderColor),
            _buildInfoField('Địa chỉ', userProvider.address, textColor,
                cardColor, borderColor),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoField(String label, String value, Color textColor,
      Color cardColor, Color borderColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
        ),
        const SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: 1.5),
            borderRadius: BorderRadius.circular(10),
            color: cardColor,
          ),
          child: Text(
            value,
            style: TextStyle(fontSize: 16, color: textColor),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}
