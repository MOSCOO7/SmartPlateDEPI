import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/api_key_store.dart';
import '../../ai/api_key_tester.dart';
import '../../app/app_strings.dart';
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

    final strings = AppStrings.of(context);
    try {
      await action();
    } on KeyFormatException catch (e) {
      if (mounted) {
        setState(
          () => _message = switch (e.problem) {
            KeyFormatProblem.empty => strings.text(
              'Paste your Gemini API key first.',
              'الصق مفتاح Gemini الأول.',
            ),
            KeyFormatProblem.hasSpaces => strings.text(
              'The key has spaces in it. Copy it again.',
              'المفتاح فيه مسافات. انسخه تاني.',
            ),
            KeyFormatProblem.wrongPrefix => strings.text(
              'A Gemini key starts with AIza or AQ. Copy it from aistudio.google.com/apikey.',
              'مفتاح Gemini بيبدأ بـ AIza أو AQ. انسخه من aistudio.google.com/apikey.',
            ),
          },
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = strings.text(
            'Unable to access secure key storage. Try again.',
            'تعذّر الوصول إلى مخزن المفاتيح الآمن. حاول مجدداً.',
          );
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
    final strings = AppStrings.of(context);
    final state = ref.watch(apiKeySettingsProvider);

    return SmartPlateCard(
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => TextButton(
          onPressed: () => ref.invalidate(apiKeySettingsProvider),
          child: Text(
            strings.text(
              'Retry loading API settings',
              'أعد تحميل إعدادات المفتاح',
            ),
          ),
        ),
        data: (settings) {
          final notifier = ref.read(apiKeySettingsProvider.notifier);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text('Gemini API key', 'مفتاح Gemini'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                settings.maskedKey ??
                    strings.text('No key saved', 'لا يوجد مفتاح محفوظ'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                enabled: !_busy,
                decoration: InputDecoration(
                  hintText: strings.text(
                    'Enter your Gemini API key',
                    'أدخل مفتاح Gemini',
                  ),
                  border: const OutlineInputBorder(),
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
                        setState(
                          () => _message = strings.text(
                            'API key saved.',
                            'تم حفظ المفتاح.',
                          ),
                        );
                      }),
                child: Text(strings.text('Save key', 'احفظ المفتاح')),
              ),
              OutlinedButton(
                onPressed: _busy || !settings.hasKey
                    ? null
                    : () => _perform(() async {
                        final result = await notifier.testKey();
                        if (mounted) {
                          setState(() {
                            _message = result == null
                                ? strings.text(
                                    'No key saved',
                                    'لا يوجد مفتاح محفوظ',
                                  )
                                : strings.isArabic
                                ? result.messageAr()
                                : result.messageEn();
                          });
                        }
                      }),
                child: Text(strings.text('Test key', 'اختبر المفتاح')),
              ),
              TextButton(
                onPressed: _busy || !settings.hasKey
                    ? null
                    : () => _perform(() async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          useRootNavigator: false,
                          builder: (context) => AlertDialog(
                            title: Text(
                              strings.text(
                                'Delete saved key?',
                                'هل تريد حذف المفتاح؟',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text(strings.cancel),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text(
                                  strings.text('Delete key', 'احذف المفتاح'),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (confirmed != true || !mounted) return;
                        await notifier.deleteKey();
                        if (!mounted) return;
                        _controller.clear();
                        setState(
                          () => _message = strings.text(
                            'API key removed.',
                            'تم حذف المفتاح.',
                          ),
                        );
                      }),
                child: Text(strings.text('Delete key', 'احذف المفتاح')),
              ),
              if (_busy) const LinearProgressIndicator(),
              if (_message != null)
                Semantics(liveRegion: true, child: Text(_message!)),
            ],
          );
        },
      ),
    );
  }
}
