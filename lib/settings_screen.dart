import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    final user = authProvider.userModel;
    final displayName =
        user?.displayName ?? authProvider.user?.displayName ?? '';
    final photoUrl = user?.photoURL ?? authProvider.user?.photoURL ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
      ),
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF8FAFC),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            leading: CircleAvatar(
              radius: 24,
              backgroundImage:
                  photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
              child:
                  photoUrl.isEmpty
                      ? Text(
                        displayName.isNotEmpty
                            ? displayName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(color: Colors.white),
                      )
                      : null,
            ),
            title: Text(
              user?.displayName ?? authProvider.user?.email ?? 'User',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E293B),
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              authProvider.user?.email ?? '',
              style: const TextStyle(color: Colors.grey),
            ),
          ),

          Divider(color: isDark ? Colors.grey[800] : Colors.grey[300]),

          // Account section
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Text(
              'Account',
              style: TextStyle(
                color: Colors.grey[400],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.person,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
            title: Text(
              'Edit profile',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
            onTap: () {
              Navigator.pushNamed(context, '/edit-profile');
            },
          ),
          ListTile(
            leading: Icon(
              Icons.lock,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
            title: Text(
              'Change password',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Change password not implemented'),
                ),
              );
            },
          ),

          Divider(color: isDark ? Colors.grey[800] : Colors.grey[300]),

          // App settings
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Text(
              'Preferences',
              style: TextStyle(
                color: Colors.grey[400],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SwitchListTile(
            value: themeProvider.isDarkMode,
            onChanged: (v) => themeProvider.setTheme(v),
            title: Text(
              'Dark mode',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
            secondary: Icon(
              isDark ? Icons.dark_mode : Icons.light_mode,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
            activeColor: const Color(0xFF3B82F6),
          ),

          Divider(color: isDark ? Colors.grey[800] : Colors.grey[300]),

          ListTile(
            leading: Icon(
              Icons.info_outline,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
            title: Text(
              'About',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Metro Mind',
                applicationVersion: '1.0.0',
                children: const [
                  Text('Metro Mind - Urban Issue Reporting App'),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          // Sign out
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                await authProvider.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushReplacementNamed('/login');
                }
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
