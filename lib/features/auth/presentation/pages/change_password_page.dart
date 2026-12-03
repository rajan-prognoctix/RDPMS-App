import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/password_rules_checklist.dart';
import '../bloc/change_password_bloc.dart';

/// Change password, opened from Edit profile (User Profile actions are
/// vendor-designed, Annex E §14). The user enters the current password, then
/// the new one twice. No design on the canvas, so it follows the Edit profile
/// style.
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<ChangePasswordBloc>().add(
      ChangePasswordSubmitted(
        currentPassword: _current.text,
        newPassword: _new.text,
      ),
    );
  }

  void _onState(BuildContext context, ChangePasswordState state) {
    final messenger = ScaffoldMessenger.of(context);
    if (state.done) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Password changed')));
      context.pop();
    } else if (state.error != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select((ChangePasswordBloc b) => b.state.saving);

    return BlocListener<ChangePasswordBloc, ChangePasswordState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: _onState,
      child: SafeArea(
        top: false,
        child: Scaffold(
          appBar: AppBar(title: const Text('Change password')),
          body: SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Form(
              key: _formKey,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PasswordField(
                      label: 'Current password',
                      controller: _current,
                      autofocus: true,
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Current password is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _PasswordField(
                      label: 'New password',
                      controller: _new,
                      validator: (v) {
                        final error = Validators.password(v);
                        if (error != null) return error;
                        if (v == _current.text) {
                          return 'New password must be different from the current one';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 6),
                    PasswordRulesChecklist(controller: _new),
                    const SizedBox(height: 12),
                    _PasswordField(
                      label: 'Confirm new password',
                      controller: _confirm,
                      action: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Please confirm the password';
                        }
                        if (v != _new.text) return 'Passwords do not match';
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Keep your password private. Don\'t reuse a password from another account.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: AppSpacing.cardPadding,
            child: GradientButton(
              label: 'Change password',
              loading: saving,
              onPressed: saving ? null : _submit,
            ),
          ),
        ),
      ),
    );
  }
}

/// Password field with a show / hide button.
class _PasswordField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final bool autofocus;
  final TextInputAction action;
  final ValueChanged<String>? onSubmitted;

  const _PasswordField({
    required this.label,
    required this.controller,
    required this.validator,
    this.autofocus = false,
    this.action = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: widget.label,
      child: TextFormField(
        controller: widget.controller,
        autofocus: widget.autofocus,
        obscureText: _obscure,
        enableSuggestions: false,
        autocorrect: false,
        textInputAction: widget.action,
        onFieldSubmitted: widget.onSubmitted,
        validator: widget.validator,
        decoration: InputDecoration(
          suffixIcon: IconButton(
            icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
            color: AppColors.textLabel,
            tooltip: _obscure ? 'Show password' : 'Hide password',
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
      ),
    );
  }
}
