import 'package:flutter/material.dart';

class ProfileOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  const ProfileOptionTile({super.key, required this.icon, required this.title, required this.value});
  @override
  Widget build(BuildContext context) => ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(value), trailing: const Icon(Icons.chevron_right));
}
