import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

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
  String _transcribedText = '';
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
            if (mounted) setState(() => _isListening = false);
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
      return;
    }

    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    } else {
      setState(() {
        _isListening = true;
        _statusText = 'Listening...';
        if (_transcribedText.isEmpty) _transcribedText = '';
      });

      await _speech.listen(
        onResult: (result) {
          setState(() {
            _transcribedText = result.recognizedWords;
            if (result.finalResult && _transcribedText.isNotEmpty) {
              _statusText = 'Tap mic to continue or save';
            }
          });
        },
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 4),
        partialResults: true,
        cancelOnError: false,
      );
    }
  }

  void _saveIdea() {
    if (_transcribedText.trim().isEmpty) return;
    Navigator.of(context).pop(_transcribedText.trim());
  }

  void _clear() {
    setState(() {
      _transcribedText = '';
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
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Color(0xFF8B949E)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'New Idea',
          style: GoogleFonts.dmSans(
            color: const Color(0xFFE6EDF3),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_transcribedText.isNotEmpty)
            TextButton(
              onPressed: _saveIdea,
              child: Text(
                'Save',
                style: GoogleFonts.dmSans(
                  color: const Color(0xFF2ECC71),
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
                  color: const Color(0xFF161B22),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isListening
                        ? const Color(0xFF2ECC71).withOpacity(0.3)
                        : const Color(0xFF30363D),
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
                              color: const Color(0xFF30363D),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Your idea will appear here...',
                              style: GoogleFonts.dmSans(
                                color: const Color(0xFF484F58),
                                fontSize: 15,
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
                              style: GoogleFonts.dmSans(
                                color: const Color(0xFFE6EDF3),
                                fontSize: 18,
                                height: 1.6,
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
              style: GoogleFonts.dmMono(
                color: _isListening
                    ? const Color(0xFF2ECC71)
                    : const Color(0xFF8B949E),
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
                        color: const Color(0xFF2ECC71)
                            .withOpacity(0.08 * (1 - _pulseController.value)),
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
                        color: const Color(0xFF2ECC71)
                            .withOpacity(0.12 * (1 - _waveController.value)),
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
                          ? const Color(0xFF2ECC71)
                          : const Color(0xFF21262D),
                      border: Border.all(
                        color: _isListening
                            ? const Color(0xFF2ECC71)
                            : const Color(0xFF30363D),
                        width: 1.5,
                      ),
                      boxShadow: _isListening
                          ? [
                              BoxShadow(
                                color:
                                    const Color(0xFF2ECC71).withOpacity(0.35),
                                blurRadius: 24,
                                spreadRadius: 2,
                              )
                            ]
                          : [],
                    ),
                    child: Icon(
                      _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                      color: _isListening
                          ? const Color(0xFF0D1117)
                          : const Color(0xFFE6EDF3),
                      size: 34,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Clear button
            if (_transcribedText.isNotEmpty && !_isListening)
              TextButton.icon(
                onPressed: _clear,
                icon: const Icon(Icons.refresh_rounded,
                    size: 16, color: Color(0xFF8B949E)),
                label: Text(
                  'Clear & Retry',
                  style: GoogleFonts.dmSans(
                    color: const Color(0xFF8B949E),
                    fontSize: 13,
                  ),
                ),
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
                        color: Color(0xFF0D1117)),
                    label: Text(
                      'Save Idea',
                      style: GoogleFonts.dmSans(
                        color: const Color(0xFF0D1117),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2ECC71),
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
        height: 20,
        decoration: BoxDecoration(
          color: const Color(0xFF2ECC71),
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}
