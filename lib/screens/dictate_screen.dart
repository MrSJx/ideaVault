import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/app_theme.dart';

class DictateScreen extends StatefulWidget {
  const DictateScreen({super.key});

  @override
  State<DictateScreen> createState() => _DictateScreenState();
}

class _DictateScreenState extends State<DictateScreen>
    with TickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;
  bool _intentionalStop = false;
  String _transcribedText = '';
  String _accumulatedText = '';
  String _statusText = 'Tap the mic to start';
  late AnimationController _pulseController;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _initSpeech();
  }

  Future<void> _initSpeech() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) {
      _speechAvailable = await _speech.initialize(
        onError: (e) => setState(() {
          _statusText = 'Error: ${e.errorMsg}';
          _isListening = false;
        }),
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (_isListening && !_intentionalStop && mounted) {
              // Auto-restart for continuous dictation
              _accumulatedText = _transcribedText;
              _startActiveListening();
            } else {
              if (mounted) setState(() => _isListening = false);
            }
          }
        },
      );
      if (mounted) setState(() {});
    } else {
      if (mounted) {
        setState(() => _statusText = 'Microphone permission denied');
      }
    }
  }

  Future<void> _toggleListening() async {
    if (!_speechAvailable) {
      await _initSpeech();
      if (!_speechAvailable) return;
    }

    if (_isListening) {
      _intentionalStop = true;
      await _speech.stop();
      setState(() {
        _isListening = false;
        if (_transcribedText.isNotEmpty) {
          _statusText = 'Tap mic to continue or save';
        } else {
          _statusText = 'Tap the mic to start';
        }
      });
    } else {
      _intentionalStop = false;
      setState(() {
        _isListening = true;
        _statusText = 'Listening continuously...';
        _accumulatedText = _transcribedText;
      });
      _startActiveListening();
    }
  }

  Future<void> _startActiveListening() async {
    if (!mounted) return;
    await _speech.listen(
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          final newText = result.recognizedWords;
          if (_accumulatedText.isNotEmpty && newText.isNotEmpty) {
            _transcribedText = '$_accumulatedText $newText';
          } else if (newText.isNotEmpty) {
            _transcribedText = newText;
          } else {
            _transcribedText = _accumulatedText;
          }
        });
      },
      listenFor: const Duration(hours: 1),
      pauseFor: const Duration(minutes: 10),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.dictation,
      ),
    );
  }

  void _saveIdea() {
    if (_transcribedText.trim().isEmpty) return;
    Navigator.of(context).pop(_transcribedText.trim());
  }

  void _clear() {
    setState(() {
      _transcribedText = '';
      _accumulatedText = '';
      _intentionalStop = true;
      _statusText = 'Tap the mic to start';
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    _speech.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: AppTheme.textSecondary(context)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'New Idea',
          style: AppTheme.headline(context).copyWith(
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_transcribedText.isNotEmpty)
            TextButton(
              onPressed: _saveIdea,
              child: Text(
                'Save',
                style: AppTheme.sans(context).copyWith(
                  color: AppColors.terracotta,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const Spacer(flex: 1),

            // Transcribed text area
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surface(context),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isListening
                        ? AppColors.terracotta.withValues(alpha: 0.3)
                        : AppTheme.borderStrong(context),
                    width: 1.2,
                  ),
                ),
                child: _transcribedText.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.record_voice_over_rounded,
                              size: 40,
                              color: AppTheme.textTertiary(context),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Your idea will appear here...',
                              style: AppTheme.body(context).copyWith(
                                color: AppTheme.textSecondary(context),
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _transcribedText,
                              style: AppTheme.headline(context).copyWith(
                                fontSize: 24,
                                height: 1.5,
                              ),
                            ),
                            if (_isListening) ...[
                              const SizedBox(height: 8),
                              _BlinkingCursor(),
                            ],
                          ],
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 40),

            // Status text
            Text(
              _statusText,
              style: AppTheme.mono(context).copyWith(
                color: _isListening
                    ? AppColors.terracotta
                    : AppTheme.textSecondary(context),
                fontSize: 12,
              ),
            )
                .animate(target: _isListening ? 1 : 0)
                .fadeIn(duration: 300.ms),

            const SizedBox(height: 24),

            // Mic button with pulse rings
            Stack(
              alignment: Alignment.center,
              children: [
                if (_isListening) ...[
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (_, __) => Container(
                      width: 100 + (_pulseController.value * 30),
                      height: 100 + (_pulseController.value * 30),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.terracotta
                            .withValues(alpha: 0.08 * (1 - _pulseController.value)),
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _waveController,
                    builder: (_, __) => Container(
                      width: 90 + (_waveController.value * 20),
                      height: 90 + (_waveController.value * 20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.terracotta
                            .withValues(alpha: 0.12 * (1 - _waveController.value)),
                      ),
                    ),
                  ),
                ],
                GestureDetector(
                  onTap: _toggleListening,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isListening
                          ? AppColors.terracotta
                          : AppTheme.surface(context),
                      border: Border.all(
                        color: _isListening
                            ? AppColors.terracotta
                            : AppTheme.border(context),
                        width: 1.5,
                      ),
                      boxShadow: _isListening
                          ? [
                              BoxShadow(
                                color: AppColors.terracotta.withValues(alpha: 0.35),
                                blurRadius: 24,
                                spreadRadius: 2,
                              )
                            ]
                          : [],
                    ),
                    child: Icon(
                      _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                      color: _isListening
                          ? AppColors.ivory
                          : AppTheme.textPrimary(context),
                      size: 34,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Clear and Continue buttons
            if (_transcribedText.isNotEmpty && !_isListening)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: _clear,
                    icon: const Icon(Icons.delete_outline_rounded,
                        size: 18, color: AppColors.errorCrimson),
                    label: Text(
                      'Clear',
                      style: AppTheme.sans(context).copyWith(
                        color: AppColors.errorCrimson,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  TextButton.icon(
                    onPressed: _toggleListening,
                    icon: const Icon(Icons.mic_none_rounded,
                        size: 18, color: AppColors.terracotta),
                    label: Text(
                      'Continue Dictating',
                      style: AppTheme.sans(context).copyWith(
                        color: AppColors.terracotta,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

            const Spacer(flex: 1),

            // Save button
            if (_transcribedText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _saveIdea,
                    icon: const Icon(Icons.check_rounded,
                        color: AppColors.ivory),
                    label: Text(
                      'Save Idea',
                      style: AppTheme.sans(context).copyWith(
                        color: AppColors.ivory,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.terracotta,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                  ),
                ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2),
              )
            else
              const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _BlinkingCursor extends StatefulWidget {
  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 2,
        height: 24,
        decoration: BoxDecoration(
          color: AppColors.terracotta,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}
