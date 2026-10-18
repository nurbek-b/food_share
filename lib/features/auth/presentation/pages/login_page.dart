import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/phone_mask.dart';
import '../../../../core/utils/validators.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/koshuna_logo.dart';
import '../bloc/auth_bloc.dart';
import 'otp_verification_page.dart';
import '../../../../shared/theme/theme_context.dart';

/// Phone-only sign-in. The user types the 9 local digits; "+996" is a fixed
/// prefix. Validation runs on blur and on submit, and the submit button stays
/// enabled so tapping it surfaces the error (design rule).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneController = TextEditingController();
  final _focusNode = FocusNode();
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _phoneController.text.isNotEmpty) {
        setState(() => _showError = true);
      }
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final error = Validators.phoneLocal(_phoneController.text);
    if (error != null) {
      setState(() => _showError = true);
      _focusNode.requestFocus();
      return;
    }
    context.read<AuthBloc>().add(
      AuthPhoneNumberSubmitted(Validators.toE164(_phoneController.text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localError = _showError
        ? Validators.phoneLocal(_phoneController.text)
        : null;
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              !previous.otpSent && current.otpSent,
          listener: (context, state) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OtpVerificationPage()),
            );
          },
          builder: (context, state) {
            final errorText = localError != null
                ? l10n.phoneFormatError
                : state.errorMessage;
            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Center(child: KoshunaLogo(markSize: 112)),
                          const SizedBox(height: 14),
                          const SizedBox(height: 4),
                          Text(
                            l10n.loginTagline,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.cs.onSurfaceVariant,
                            ),
                          ),
                          if (state.sessionExpired) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: context.palette.accentSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.lock_clock_outlined),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(l10n.sessionExpired)),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 32),
                          TextField(
                            controller: _phoneController,
                            focusNode: _focusNode,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [
                              AutofillHints.telephoneNumberNational,
                            ],
                            inputFormatters: const [PhoneMaskFormatter()],
                            onChanged: (_) {
                              if (_showError) setState(() {});
                            },
                            onSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              labelText: l10n.phoneNumber,
                              hintText: '(555) 12 34 56',
                              prefixText: '+996 ',
                              helperText: l10n.phoneFormatHelp,
                              errorText: errorText,
                              errorMaxLines: 2,
                            ),
                          ),
                          const SizedBox(height: 16),
                          AppPrimaryButton(
                            label: l10n.sendCode,
                            isLoading: state.isSubmittingPhone,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
