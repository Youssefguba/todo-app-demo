import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/enums.dart';
import '../../blocs/settings/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<SettingsCubit>(),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatefulWidget {
  const _SettingsView();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  bool _signingIn = false;

  Future<void> _linkGoogle() async {
    setState(() => _signingIn = true);
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await FirebaseAuth.instance.currentUser?.linkWithCredential(credential);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Google account linked! Data will sync across devices.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ListTile(title: Text('Appearance'), titleTextStyle: TextStyle(fontWeight: FontWeight.bold)),
          BlocBuilder<SettingsCubit, SettingsState>(
            builder: (ctx, state) => Column(
              children: ThemePreference.values.map((t) {
                final label = switch (t) {
                  ThemePreference.system => 'System Default',
                  ThemePreference.light => 'Light',
                  ThemePreference.dark => 'Dark',
                };
                return ListTile(
                  title: Text(label),
                  leading: Radio<ThemePreference>(
                    value: t,
                    groupValue: state.theme,
                    onChanged: (v) => ctx.read<SettingsCubit>().setTheme(v!),
                  ),
                  onTap: () => ctx.read<SettingsCubit>().setTheme(t),
                );
              }).toList(),
            ),
          ),
          const Divider(),
          const ListTile(title: Text('Account & Sync'), titleTextStyle: TextStyle(fontWeight: FontWeight.bold)),
          StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (_, snap) {
              final user = snap.data;
              final isAnon = user?.isAnonymous ?? true;
              return ListTile(
                leading: const Icon(Icons.account_circle_outlined),
                title: Text(isAnon ? 'Anonymous account' : user?.email ?? user?.displayName ?? 'Signed in'),
                subtitle: Text(isAnon ? 'Link Google to sync across devices' : 'Data syncs across devices'),
                trailing: isAnon
                    ? _signingIn
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                        : FilledButton.tonal(onPressed: _linkGoogle, child: const Text('Link Google'))
                    : const Icon(Icons.check_circle, color: Colors.green),
              );
            },
          ),
        ],
      ),
    );
  }
}
