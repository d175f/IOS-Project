import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/theme_provider.dart';
import '../services/secure_pin_service.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/pin_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool? _hasPin;

  @override
  void initState() {
    super.initState();
    _refreshPinStatus();
  }

  String? get _userId => context.read<AuthProvider>().currentUser?.id;

  Future<void> _refreshPinStatus() async {
    final String? userId = _userId;
    if (userId == null) return;
    final bool has = await context.read<SecurePinService>().hasPin(userId);
    if (mounted) setState(() => _hasPin = has);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editName() async {
    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _EditNameSheet(),
    );
    if (saved == true) _showSnack('Profile saved');
  }

  Future<void> _setPin() async {
    final SecurePinService service = context.read<SecurePinService>();
    final String userId = _userId!;
    final String? pin = await showDialog<String>(
      context: context,
      builder: (_) => const _NewPinDialog(),
    );
    if (pin == null) return;
    await service.savePin(userId, pin);
    await _refreshPinStatus();
    _showSnack('Booking PIN saved in secure storage');
  }

  Future<void> _removePin() async {
    final SecurePinService service = context.read<SecurePinService>();
    final String userId = _userId!;
    final bool ok = await PinPromptDialog.show(
      context,
      pinService: service,
      userId: userId,
      title: 'Enter current PIN',
    );
    if (!ok) return;
    await service.removePin(userId);
    await _refreshPinStatus();
    _showSnack('Booking PIN removed');
  }

  Future<void> _logout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Your favorites and bookings stay saved in this account.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('confirmLogoutButton'),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final User? user = context.watch<AuthProvider>().currentUser;
    final ThemeProvider theme = context.watch<ThemeProvider>();
    final int favorites = context.watch<FavoriteProvider>().count;
    final int bookings = context.watch<BookingProvider>().all.length;
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme colors = Theme.of(context).colorScheme;

    if (user == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: false,
        titleTextStyle: text.headlineSmall,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(user.initials)),
              title: Text(
                user.name,
                key: const Key('profileName'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(user.email, key: const Key('profileEmail')),
              trailing: IconButton(
                key: const Key('editProfileButton'),
                tooltip: 'Edit name',
                onPressed: _editName,
                icon: const Icon(Icons.edit),
              ),
            ),
          ),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.favorite),
                  title: const Text('My favorites'),
                  trailing: Text('$favorites'),
                  onTap: () => context.go('/favorites'),
                ),
                ListTile(
                  leading: const Icon(Icons.luggage),
                  title: const Text('My bookings'),
                  trailing: Text('$bookings'),
                  onTap: () => context.go('/bookings'),
                ),
              ],
            ),
          ),
          const _SectionTitle('Settings'),
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  key: const Key('darkModeSwitch'),
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Dark mode'),
                  subtitle: const Text('Same for every account on this phone'),
                  value: theme.isDark,
                  onChanged: (bool v) =>
                      context.read<ThemeProvider>().setDarkMode(v),
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('Booking PIN'),
                  subtitle: Text(_pinStatusText()),
                  trailing: _hasPin == true
                      ? TextButton(
                          onPressed: _removePin,
                          child: const Text('Remove'),
                        )
                      : TextButton(
                          key: const Key('setPinButton'),
                          onPressed: _hasPin == null ? null : _setPin,
                          child: const Text('Set PIN'),
                        ),
                ),
              ],
            ),
          ),
          const _SectionTitle('More'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('About TravelBook'),
              subtitle: const Text('Version ${AppConstants.appVersion}'),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: AppConstants.appName,
                applicationVersion: AppConstants.appVersion,
                applicationLegalese:
                    'University project, Narxoz University.\n'
                    'Accounts and bookings are a local demo: they are '
                    'stored only on this device. Products: DummyJSON '
                    'demo API. Photos: Unsplash.',
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            key: const Key('logoutButton'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
            ),
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log out'),
          ),
          const SizedBox(height: 16),
          Text(
            'Local demo account: your data is stored only on this device. '
            'No server is used.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  String _pinStatusText() {
    if (_hasPin == null) return 'Checking…';
    if (_hasPin!) return 'On · asked before every booking';
    return 'Off · stored encrypted when set';
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _EditNameSheet extends StatefulWidget {
  const _EditNameSheet();

  @override
  State<_EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<_EditNameSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: context.read<AuthProvider>().currentUser?.name ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthProvider>().updateName(_name.text);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Edit name', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('profileNameField'),
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: Validators.name,
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('saveProfileButton'),
                onPressed: _save,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewPinDialog extends StatefulWidget {
  const _NewPinDialog();

  @override
  State<_NewPinDialog> createState() => _NewPinDialogState();
}

class _NewPinDialogState extends State<_NewPinDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _pin = TextEditingController();
  final TextEditingController _repeat = TextEditingController();

  @override
  void dispose() {
    _pin.dispose();
    _repeat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set booking PIN'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text('You will enter this PIN to confirm bookings.'),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('newPinField'),
              controller: _pin,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '4-digit PIN',
                counterText: '',
              ),
              validator: (String? v) => SecurePinService.isValidFormat(v ?? '')
                  ? null
                  : 'Enter exactly 4 digits',
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('repeatPinField'),
              controller: _repeat,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Repeat PIN',
                counterText: '',
              ),
              validator: (String? v) =>
                  v == _pin.text ? null : 'PINs do not match',
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: const Key('savePinButton'),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_pin.text);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
