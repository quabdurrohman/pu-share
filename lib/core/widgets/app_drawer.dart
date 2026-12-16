import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../router/app_routes.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            child: Text('PUShare', style: TextStyle(fontSize: 24)),
          ),
          _item(context, Icons.home, 'Home', AppRoutes.home),
          _item(context, Icons.upload, 'Upload', AppRoutes.upload),
          _item(context, Icons.folder, 'My uploads', AppRoutes.myUploads),
          _item(context, Icons.download, 'Downloads', AppRoutes.downloads),
          _item(context, Icons.person, 'Account', AppRoutes.account),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String title, String route) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // close the drawer
        context.go(route);      // switch screen
      },
    );
  }
}