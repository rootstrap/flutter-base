import 'package:app/presentation/resources/resources.dart';
import 'package:app/presentation/ui/pages/auth/login/login_form.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: kIsWeb ? Dimen.authFormMaxWidth : double.infinity,
          ),
          child: const Card(
            child: Padding(
              padding: EdgeInsets.all(Dimen.spacingM),
              child: LoginForm(),
            ),
          ),
        ),
      ),
    );
  }
}
