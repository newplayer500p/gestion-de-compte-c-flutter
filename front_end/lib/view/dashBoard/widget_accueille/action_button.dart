import 'package:flutter/material.dart';

class ActionButtons extends StatelessWidget {
  final ThemeData theme;
  const ActionButtons({Key? key, required this.theme}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 420;

        // boutons réutilisables
        final loginButton = ElevatedButton.icon(
          onPressed: () => Navigator.of(context).pushNamed('/login'),
          icon: const Icon(Icons.login),
          label: const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Text('Se connecter', style: TextStyle(fontSize: 16)),
          ),
          style: ElevatedButton.styleFrom(
            foregroundColor: theme.colorScheme.onPrimary,
            backgroundColor: theme.colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        final signupButton = OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pushNamed('/signup'),
          icon: const Icon(Icons.person_add),
          label: const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Text('Créer un compte', style: TextStyle(fontSize: 16)),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: theme.colorScheme.primary,
            side: BorderSide(color: theme.colorScheme.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        if (isWide) {
          // largeur bornée : on peut utiliser Expanded dans une Row
          return Row(
            children: [
              Expanded(child: loginButton),
              const SizedBox(width: 12),
              Expanded(child: signupButton),
            ],
          );
        } else {
          // mobile : Column (shrink-wrap) -> NE PAS utiliser Expanded ici
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.stretch, // full width buttons
            children: [loginButton, const SizedBox(height: 10), signupButton],
          );
        }
      },
    );
  }
}
