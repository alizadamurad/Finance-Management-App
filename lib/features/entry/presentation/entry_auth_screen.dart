import 'package:finmanage/core/presentation/fino_bottom_sheet.dart';
import 'package:finmanage/core/theme/fino_theme.dart';
import 'package:finmanage/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'widgets/entry_components.dart';

class EntryAccountDraft {
  const EntryAccountDraft({required this.name, required this.email});

  final String name;
  final String email;
}

class EntryAuthScreen extends StatefulWidget {
  const EntryAuthScreen({
    super.key,
    required this.isSignUp,
    required this.onBack,
    required this.onSwitch,
    required this.onDemo,
    required this.onCreate,
  });

  final bool isSignUp;
  final VoidCallback onBack;
  final VoidCallback onSwitch;
  final VoidCallback onDemo;
  final ValueChanged<EntryAccountDraft> onCreate;

  @override
  State<EntryAuthScreen> createState() => _EntryAuthScreenState();
}

class _EntryAuthScreenState extends State<EntryAuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _passwordHidden = true;
  bool _googleSignInInProgress = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    if (widget.isSignUp) {
      widget.onCreate(
        EntryAccountDraft(name: _name.text.trim(), email: _email.text.trim()),
      );
    } else {
      widget.onDemo();
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_googleSignInInProgress) return;
    FocusScope.of(context).unfocus();
    setState(() => _googleSignInInProgress = true);
    try {
      // Show the loading state until Google sign-in is wired up.
      await Future<void>.delayed(const Duration(milliseconds: 750));
    } finally {
      if (mounted) setState(() => _googleSignInInProgress = false);
    }
  }

  Future<void> _previewReset() async {
    FocusScope.of(context).unfocus();
    final result = await showFinoBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.finoColors.cardBg,
      builder: (_) => _PasswordResetSheet(initialEmail: _email.text),
    );
    if (!mounted || result != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).entryResetDone)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final signUp = widget.isSignUp;
    final l10n = AppLocalizations.of(context);
    final colors = context.finoColors;
    final text = context.finoText;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              EntryHeader(onBack: widget.onBack),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.safeBg, colors.cardBg],
                  ),
                  border: Border.all(color: colors.cardBorder),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 7,
                  children: [
                    Text(
                      signUp ? l10n.entrySignUpTitle : l10n.entrySignInTitle,
                      style: text.headlineMedium?.copyWith(
                        fontSize: 29,
                        height: 1.12,
                        letterSpacing: -1,
                      ),
                    ),
                    Text(
                      signUp ? l10n.entrySignUpIntro : l10n.entrySignInIntro,
                      style: text.bodySmall?.copyWith(
                        color: colors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    if (signUp) ...[
                      const Divider(),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          for (final (icon, title) in [
                            (
                              LucideIcons.chartNoAxesColumnIncreasing,
                              l10n.entryBenefitBudget,
                            ),
                            (LucideIcons.piggyBank, l10n.entryBenefitSavings),
                            (
                              LucideIcons.repeat,
                              l10n.entryBenefitSubscriptions,
                            ),
                          ])
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 4,
                              children: [
                                Icon(icon, size: 13, color: colors.safe),
                                Text(
                                  title,
                                  style: text.labelSmall?.copyWith(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Form(
                key: _form,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 9,
                  children: [
                    if (signUp)
                      _Field(
                        label: l10n.profileName,
                        input: TextFormField(
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: _fieldDecoration(
                            context,
                            l10n.entryNameHint,
                          ),
                          validator: (value) => (value ?? '').trim().isEmpty
                              ? l10n.entryNameRequired
                              : null,
                        ),
                      ),
                    _Field(
                      label: l10n.profileEmail,
                      input: TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        decoration: _fieldDecoration(
                          context,
                          l10n.entryEmailHint,
                        ),
                        validator: (value) => _validateEmail(value, l10n),
                      ),
                    ),
                    _Field(
                      label: l10n.entryPassword,
                      input: TextFormField(
                        obscureText: _passwordHidden,
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration:
                            _fieldDecoration(
                              context,
                              l10n.entryPasswordHint,
                            ).copyWith(
                              helperText: signUp
                                  ? l10n.entryPasswordLength
                                  : null,
                              suffixIcon: IconButton(
                                tooltip: _passwordHidden
                                    ? l10n.entryPasswordShow
                                    : l10n.entryPasswordHide,
                                onPressed: () => setState(
                                  () => _passwordHidden = !_passwordHidden,
                                ),
                                icon: Icon(
                                  _passwordHidden
                                      ? LucideIcons.eye
                                      : LucideIcons.eyeOff,
                                  size: 18,
                                ),
                              ),
                            ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.entryPasswordRequired;
                          }
                          if (signUp && value.length < 8) {
                            return l10n.entryPasswordLength;
                          }
                          return null;
                        },
                      ),
                    ),
                    if (!signUp)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: _previewReset,
                          child: Text(l10n.entryForgotPassword),
                        ),
                      ),
                    EntryPrimaryButton(
                      label: signUp ? l10n.entrySignUp : l10n.entrySignIn,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
              Row(
                spacing: 8,
                children: [
                  const Expanded(child: Divider()),
                  Text(
                    l10n.entryOr,
                    style: text.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              OutlinedButton.icon(
                onPressed: _googleSignInInProgress ? null : _signInWithGoogle,
                icon: _googleSignInInProgress
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const _GoogleMark(),
                label: Text(
                  l10n.entryGoogleSignIn,
                  textAlign: TextAlign.center,
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: colors.cardBg,
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.cardBorder),
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    signUp ? l10n.entryHaveAccount : l10n.entryNewHere,
                    style: text.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onSwitch,
                    child: Text(signUp ? l10n.entrySignIn : l10n.entrySignUp),
                  ),
                ],
              ),
              Material(
                color: colors.cardBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: colors.cardBorder),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: widget.onDemo,
                  child: Padding(
                    padding: const EdgeInsets.all(9),
                    child: Row(
                      spacing: 8,
                      children: [
                        Container(
                          width: 31,
                          height: 31,
                          decoration: BoxDecoration(
                            color: colors.safeBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            LucideIcons.layers,
                            size: 16,
                            color: colors.safe,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                l10n.entryExploreDemo,
                                style: text.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                l10n.entryExploreDemoBody,
                                style: text.labelSmall?.copyWith(
                                  fontSize: 10.5,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.arrowRight,
                          size: 16,
                          color: colors.safe,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String? _validateEmail(String? value, AppLocalizations l10n) {
  final email = value?.trim() ?? '';
  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
      ? null
      : l10n.entryEmailInvalid;
}

InputDecoration _fieldDecoration(
  BuildContext context,
  String hint,
) => InputDecoration(
  hintText: hint,
  // The visible caption supplies the label, while the hint gives an example.
  hintMaxLines: 2,
  fillColor: context.finoColors.cardBg,
);

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.input});

  final String label;
  final Widget input;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Text(
        label,
        style: context.finoText.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      Semantics(label: label, child: input),
    ],
  );
}

class _PasswordResetSheet extends StatefulWidget {
  const _PasswordResetSheet({required this.initialEmail});

  final String initialEmail;

  @override
  State<_PasswordResetSheet> createState() => _PasswordResetSheetState();
}

class _PasswordResetSheetState extends State<_PasswordResetSheet> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() == true) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          18,
          0,
          18,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text(l10n.entryResetTitle, style: context.finoText.titleLarge),
              Text(l10n.entryResetInfo),
              _Field(
                label: l10n.profileEmail,
                input: TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: _fieldDecoration(context, l10n.entryEmailHint),
                  validator: (value) => _validateEmail(value, l10n),
                ),
              ),
              EntryPrimaryButton(
                label: l10n.entryResetAction,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: SizedBox(
      width: 18,
      height: 18,
      child: CustomPaint(painter: _GoogleMarkPainter()),
    ),
  );
}

class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 18, size.height / 18);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;
    const ring = Rect.fromLTWH(2, 2, 14, 14);
    for (final (start, sweep, color) in const [
      (.0, .8, Color(0xFF4285F4)),
      (.8, 1.6, Color(0xFF34A853)),
      (2.4, 1.35, Color(0xFFFBBC05)),
      (3.75, 1.7, Color(0xFFEA4335)),
    ]) {
      canvas.drawArc(ring, start, sweep, false, stroke..color = color);
    }
    canvas.drawLine(
      const Offset(9, 9),
      const Offset(17.6, 9),
      stroke..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleMarkPainter oldDelegate) => false;
}
