import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../bloc/auth_bloc.dart';

/// Firebase phone auth always sends a 6-digit SMS code (not configurable),
/// so this screen is 6 digits even though the first design drafted 4.
class OtpVerificationPage extends StatefulWidget {
  const OtpVerificationPage({super.key});

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final _codeController = TextEditingController();
  bool _showError = false;
  late final AuthBloc _authBloc;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _authBloc = context.read<AuthBloc>();
  }

  @override
  void dispose() {
    _codeController.dispose();
    // Allow the login screen to push this page again next time.
    _authBloc.add(const AuthOtpFlowReset());
    super.dispose();
  }

  void _submit() {
    if (Validators.smsCode(_codeController.text) != null) {
      setState(() => _showError = true);
      return;
    }
    context.read<AuthBloc>().add(AuthOtpSubmitted(_codeController.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.enterCode)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              final localError =
                  _showError && Validators.smsCode(_codeController.text) != null
                  ? l10n.codeLengthError
                  : null;
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.otpSentMessage, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _codeController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    onChanged: (_) {
                      if (_showError) setState(() {});
                    },
                    onSubmitted: (_) => _submit(),
                    style: const TextStyle(fontSize: 24, letterSpacing: 8),
                    decoration: InputDecoration(
                      hintText: '------',
                      errorText: localError ?? state.errorMessage,
                      errorMaxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppPrimaryButton(
                    label: l10n.verify,
                    isLoading: state.isVerifyingOtp,
                    onPressed: _submit,
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(l10n.changeNumber),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
