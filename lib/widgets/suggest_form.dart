import 'package:aktivizam/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class SuggestSheet extends StatelessWidget {
  final String initialUrl;
  final String? initialSubject;

  const SuggestSheet({super.key, this.initialUrl = '', this.initialSubject});

  @override
  Widget build(BuildContext context) {
    return SuggestForm(
      bottomPadding: MediaQuery.of(context).padding.bottom,
      initialUrl: initialUrl,
      initialSubject: initialSubject,
    );
  }
}

class SuggestDialog extends StatelessWidget {
  final String initialUrl;
  final String? initialSubject;

  const SuggestDialog({super.key, this.initialUrl = '', this.initialSubject});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SuggestForm(bottomPadding: 0, initialUrl: initialUrl, initialSubject: initialSubject),
      ),
    );
  }
}

class SuggestForm extends StatefulWidget {
  final double bottomPadding;
  final String initialUrl;
  final String? initialSubject;

  const SuggestForm({super.key, this.bottomPadding = 0, this.initialUrl = '', this.initialSubject});

  @override
  State<SuggestForm> createState() => _SuggestFormState();
}

class _SuggestFormState extends State<SuggestForm> {
  final _urlCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _urlCtrl.text = widget.initialUrl;
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  /// Shown under the URL field; entered text is never cleared on an error.
  String? _urlError;

  Future<void> _submit() async {
    final url = _urlCtrl.text.trim();
    if (url.isEmpty) {
      setState(() => _urlError = 'Upiši adresu stranice.');
      return;
    }
    setState(() => _urlError = null);
    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();

    final subject = Uri.encodeComponent(
      widget.initialSubject ?? 'Prijedlog resursa${title.isNotEmpty ? ": $title" : ""}',
    );
    final bodyLines = [
      'URL: $url',
      if (title.isNotEmpty) '\nNaziv: $title',
      if (desc.isNotEmpty) '\nOpis: $desc',
      '\n\n---\nPoslan putem Uradi sad app',
    ];
    final body = Uri.encodeComponent(bodyLines.join());

    bool opened;
    try {
      opened = await launchUrl(
        Uri.parse('mailto:arilus.hr@gmail.com?subject=$subject&body=$body'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;
    if (opened) {
      Navigator.of(context).pop();
    } else {
      setState(() => _urlError = 'Nije moguće otvoriti email klijent. Prijedlog je sačuvan, pokušaj ponovno.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.lg + widget.bottomPadding + inset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(header: true, child: Text('Predloži resurs', style: text.headlineSmall)),
          const SizedBox(height: Space.sm),
          Text(
            'Poznaješ dobar alat ili organizaciju? Pošalji prijedlog — uredit ćemo i dodati.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: Space.lg),
          SuggestField(
            controller: _urlCtrl,
            label: 'URL *',
            hint: 'https://...',
            keyboardType: TextInputType.url,
            errorText: _urlError,
            onChanged: (_) {
              if (_urlError != null) setState(() => _urlError = null);
            },
          ),
          const SizedBox(height: Space.md),
          SuggestField(
            controller: _titleCtrl,
            label: 'Naziv (opcionalno)',
            hint: 'Npr. Popravi.to',
          ),
          const SizedBox(height: Space.md),
          SuggestField(
            controller: _descCtrl,
            label: 'Kratki opis (opcionalno)',
            hint: 'Što ova stranica radi?',
            maxLines: 3,
          ),
          const SizedBox(height: Space.lg),
          Tooltip(
            message: 'Otvara email klijent (arilus.hr@gmail.com)',
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.mail_outline),
                label: const Text('Pošalji email'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A labelled field using the theme's square, ink-edged decoration.
class SuggestField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const SuggestField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        errorMaxLines: 3,
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
    );
  }
}
