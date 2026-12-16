import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:memora_app/core/services/auth.service.dart';
import 'package:memora_app/core/widgets/button.widget.dart';
import 'package:memora_app/l10n/app_localizations.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/landing-bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              // invisible box
              SizedBox(height: 24),

              // Logo and baseline
              Column(
                spacing: 16,
                children: [
                  SvgPicture.asset(
                    'assets/logos/logo-light-h.svg',
                    width: 300,
                    height: 60,
                  ),
                  Text(
                    l10n.landingTagline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.surface,
                        ),
                  ),
                ],
              ),

              // Inscription / Connexion
              Column(
                spacing: 32,
                children: [
                  ButtonWidget(
                    label: l10n.landingCta,
                    variant: ButtonVariant.primary,
                    size: ButtonSize.big,
                    // v2: no account wall. An anonymous session starts the
                    // book; the account is offered later to keep it.
                    onPressed: () async {
                      final ok = await AuthService().signInAnonymously();
                      if (!ok || !context.mounted) return;
                      Navigator.pushNamed(context, '/create_book_page');
                    },
                    fullWidth: true,
                  ),
                  Column(
                    children: [
                      Text(l10n.landingLogin,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.surface,
                              )),
                      ButtonWidget(
                        label: 'Se connecter',
                        variant: ButtonVariant.ghost,
                        size: ButtonSize.big,
                        onPressed: () {
                          Navigator.pushNamed(context, '/login_page');
                        },
                      ),
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
