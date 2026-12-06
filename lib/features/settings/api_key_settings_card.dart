import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/api_key_controller.dart';
import '../../widgets/smart_plate_card.dart';

class ApiKeySettingsCard extends ConsumerStatefulWidget {
  const ApiKeySettingsCard({super.key});

  @override
  ConsumerState<ApiKeySettingsCard> createState() => _ApiKeySettingsCardState();
}

class _ApiKeySettingsCardState extends ConsumerState<ApiKeySettingsCard> {
  final _controller = TextEditingController();
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _message = null;
    });

    try {
      await action();
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = 'Operation failed. Check your key and try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(apiKeySettingsProvider);

    return SmartPlateCard(
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => TextButton(
          onPressed: () => ref.invalidate(apiKeySettingsProvider),
          child: const Text('Retry loading API settings'),
        ),
        data: (settings) {
          final notifier = ref.read(apiKeySettingsProvider.notifier);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Gemini API key',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(settings.maskedKey ?? 'No key saved'),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                enabled: !_busy,
                decoration: const InputDecoration(
                  hintText: 'Enter your Gemini API key',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () => _perform(() async {
                        await notifier.saveKey(_controller.text);
                        if (!mounted) return;
                        _controller.clear();
                        setState(() => _message = 'API key saved.');
                      }),
                child: const Text('Save key'),
              ),
              OutlinedButton(
                onPressed: _busy || !settings.hasKey
                    ? null
                    : () => _perform(() async {
                        await notifier.testKey();
                        if (mounted) {
                          setState(() {
                            _message = 'Key test completed.';
                          });
                        }
                      }),
                child: const Text('Test key'),
              ),
              TextButton(
                onPressed: _busy || !settings.hasKey
                    ? null
                    : () => _perform(() async {
                        await notifier.deleteKey();
                        if (!mounted) return;
                        _controller.clear();
                        setState(() => _message = 'API key removed.');
                      }),
                child: const Text('Delete key'),
              ),
              if (_busy) const LinearProgressIndicator(),
              if (_message != null) Text(_message!),
            ],
          );
        },
      ),
    );
  }
}
