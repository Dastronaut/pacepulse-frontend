import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/ui/ui.dart';
import '../gallery.dart';

class InputsGalleryPage extends StatefulWidget {
  const InputsGalleryPage({super.key});

  @override
  State<InputsGalleryPage> createState() => _InputsGalleryPageState();
}

class _InputsGalleryPageState extends State<InputsGalleryPage> {
  final TextEditingController _defaultController = TextEditingController();
  final TextEditingController _hintController = TextEditingController();
  final TextEditingController _errorController = TextEditingController();
  bool _notificationsEnabled = false;
  bool _darkModeEnabled = true;
  bool _onlyPrs = false;

  @override
  void dispose() {
    _defaultController.dispose();
    _hintController.dispose();
    _errorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        GallerySection(
          title: 'PPTextField - Default',
          child: Column(
            spacing: PPSpacing.s3,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PPTextField(
                label: 'Email',
                controller: _defaultController,
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'PPTextField - With Hint',
          child: Column(
            spacing: PPSpacing.s3,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PPTextField(
                label: 'Username',
                controller: _hintController,
                hint: 'Enter your username',
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'PPTextField - Error State',
          child: Column(
            spacing: PPSpacing.s3,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PPTextField(
                label: 'Password',
                controller: _errorController,
                errorText: 'At least 8 characters — add a few more.',
                obscureText: true,
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'PPTextField - Disabled',
          child: Column(
            spacing: PPSpacing.s3,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PPTextField(
                label: 'Locked Field',
                enabled: false,
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'PPSettingsGroup',
          child: PPSettingsGroup(
            children: [
              PPSettingsRow.toggle(
                icon: PPIcons.bell,
                title: 'Notifications',
                value: _notificationsEnabled,
                onChanged: (value) =>
                    setState(() => _notificationsEnabled = value),
              ),
              PPSettingsRow.value(
                icon: PPIcons.gauge,
                title: 'Units',
                value: 'Metric',
                onTap: () {},
              ),
              PPSettingsRow.toggle(
                icon: PPIcons.zap,
                title: 'Dark Mode',
                value: _darkModeEnabled,
                onChanged: (value) =>
                    setState(() => _darkModeEnabled = value),
              ),
              PPSettingsRow.plain(
                icon: PPIcons.user,
                title: 'Profile',
                onTap: () {},
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'PPToggle (standalone)',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Only personal records',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              PPToggle(
                value: _onlyPrs,
                onChanged: (v) => setState(() => _onlyPrs = v),
                semanticLabel: 'Only personal records',
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'PPSettingsGroup (inset 16)',
          child: PPSettingsGroup(
            dividerInset: 16,
            children: [
              PPSettingsRow.plain(
                icon: PPIcons.user,
                title: 'Profile',
                onTap: () {},
              ),
              PPSettingsRow.plain(
                icon: PPIcons.bell,
                title: 'Alerts',
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}
