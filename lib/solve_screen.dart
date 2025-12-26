/*
LEGACY VIDEO SOLVE SCREEN (disabled)

Core product pivot removed movie/video playback.
This legacy implementation is kept commented to avoid breaking history.


import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'scene.dart';
import 'scene_repository.dart';
import 'stats_service.dart';

class SolveScreen extends StatefulWidget {
  final StatsService stats;
  final VoidCallback onStatsChanged;

  const SolveScreen({
    super.key,
    required this.stats,
    required this.onStatsChanged,
  });

  @override
  State<SolveScreen> createState() => _SolveScreenState();
}

class _SolveScreenState extends State<SolveScreen> {
  static const Color _bg = Color(0xFF0E0E0E);
  static const Color _primaryText = Color(0xFFFFFFFF);
  static const Color _secondaryText = Color(0xFF9E9E9E);
  static const Color _correct = Color(0xFF2ECC71);
  static const Color _wrong = Color(0xFFE74C3C);
  static const Color _accent = Color(0xFFF5C542);

  static const Color _surface = Color(0xFF161616);
  static const Color _surface2 = Color(0xFF1C1C1C);

  static const String _scenesAssetPath = 'assets/scenes/scenes.json';
  static const SceneRepository _repo = SceneRepository();

  VideoPlayerController? _videoController;

  bool _loading = true;
  String? _loadError;
  List<Scene> _scenes = const [];
  int _currentSceneIndex = 0;

  final TextEditingController _englishController = TextEditingController();
  final TextEditingController _turkishController = TextEditingController();

  bool _englishSubmitted = false;
  bool _turkishSubmitted = false;

  bool? _englishCorrect;
  bool? _turkishCorrect;

  bool _advanceInProgress = false;

  @override
  void initState() {
    super.initState();
    _loadScenes();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _englishController.dispose();
    _turkishController.dispose();
    super.dispose();
  }

  Future<void> _loadScenes() async {
    try {
      final scenes = await _repo.loadScenesFromAssets(_scenesAssetPath);
      if (!mounted) return;
      if (scenes.isEmpty) {
        setState(() {
          _loading = false;
          _loadError = 'No scenes found in JSON.';
          _scenes = const [];
        });
        return;
      }

      setState(() {
        _scenes = scenes;
        _currentSceneIndex = 0;
        _loading = false;
        _loadError = null;
      });

      await _initVideoForCurrentScene();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Failed to load scenes.';
        _scenes = const [];
      });
    }
  }

  Scene? get _currentScene {
    if (_currentSceneIndex < 0 || _currentSceneIndex >= _scenes.length) {
      return null;
    }
    return _scenes[_currentSceneIndex];
  }

  Future<void> _initVideoForCurrentScene() async {
    final scene = _currentScene;
    if (scene == null) return;

    final previous = _videoController;
    final next = VideoPlayerController.asset(scene.videoAsset);
    _videoController = next;
    await next.initialize();
    await previous?.dispose();

    if (!mounted) return;
    setState(() {});
  }

  String _normalize(String input) {
    final lowered = input.toLowerCase();
    final noPunct = lowered.replaceAll(RegExp(r"[\?\!\.,\"'\(\)\[\]\{\}:;]"), '');
    final collapsedSpaces = noPunct.replaceAll(RegExp(r'\s+'), ' ');
    return collapsedSpaces.trim();
  }

  bool _isAccepted(String raw, List<String> accepted) {
    final normalized = _normalize(raw);
    for (final answer in accepted) {
      if (normalized == _normalize(answer)) return true;
    }
    return false;
  }

  void _submitEnglish() {
    if (_englishSubmitted) return;

    final raw = _englishController.text;
    final scene = _currentScene;
    if (scene == null) return;

    final accepted = <String>[...scene.englishAnswers, ...scene.englishVariants];
    final correct = _isAccepted(raw, accepted);

    setState(() {
      _englishSubmitted = true;
      _englishCorrect = correct;
    });

    widget.stats.incrementEnglish(correct: correct);
    widget.onStatsChanged();
  }

  void _submitTurkish() {
    if (!_englishSubmitted || _turkishSubmitted) return;

    final raw = _turkishController.text;
    final scene = _currentScene;
    if (scene == null) return;
    final correct = _isAccepted(raw, scene.turkishAnswers);

    setState(() {
      _turkishSubmitted = true;
      _turkishCorrect = correct;
    });

    widget.stats.incrementTurkish(correct: correct);
    widget.onStatsChanged();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Solve')),
        body: SafeArea(
          child: Center(
            child: Text(_loadError!),
          ),
        ),
      );
    }

    final scene = _currentScene;
    if (scene == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Solve')),
        body: const SafeArea(
          child: Center(child: Text('No scene to show.')),
        ),
      );
    }

    final bothSubmitted = _englishSubmitted && _turkishSubmitted;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Solve',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildVideoCard(),
              const SizedBox(height: 16),
              _buildEnglishInput(),
              if (_englishSubmitted) ...[
                const SizedBox(height: 12),
                _buildResultRow(_englishCorrect),
              ],
              if (_englishSubmitted) ...[
                const SizedBox(height: 20),
                _buildTurkishInput(),
              ],
              if (_turkishSubmitted) ...[
                const SizedBox(height: 12),
                _buildResultRow(_turkishCorrect),
              ],
              if (bothSubmitted) ...[
                const SizedBox(height: 24),
                _buildCorrectAnswersCard(scene),
                const SizedBox(height: 16),
                _buildNextButton(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoCard() {
    final controller = _videoController;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 18,
                offset: Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: (controller != null && controller.value.isInitialized)
                ? VideoPlayer(controller)
                : const Center(child: CircularProgressIndicator()),
          ),
        ),
        const SizedBox(height: 12),
        _buildVideoControls(controller),
      ],
    );
  }

  Widget _buildVideoControls(VideoPlayerController? controller) {
    final initialized = controller != null && controller.value.isInitialized;
    final playing = controller != null && controller.value.isPlaying;

    return SizedBox(
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _surface2,
          foregroundColor: _primaryText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ).copyWith(
          overlayColor: const WidgetStatePropertyAll(Colors.white12),
        ),
        onPressed: initialized
            ? () {
                setState(() {
                  if (playing) {
                    controller.pause();
                  } else {
                    controller.play();
                  }
                });
              }
            : null,
        child: Text(
          playing ? 'Pause' : 'Play',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildEnglishInput() {
    final borderColor = _borderColorFor(
      submitted: _englishSubmitted,
      correct: _englishCorrect,
    );

    return TextField(
      controller: _englishController,
      enabled: !_englishSubmitted,
      textInputAction: TextInputAction.done,
      style: const TextStyle(
        color: _primaryText,
        fontWeight: FontWeight.w500,
      ),
      decoration: _inputDecoration(
        labelText: 'English',
        hintText: 'Type what you heard (English)',
        borderColor: borderColor,
        suffix: _buildSuffixResultIcon(
          show: _englishSubmitted,
          correct: _englishCorrect == true,
        ),
      ),
      onSubmitted: (_) => _submitEnglish(),
    );
  }

  Widget _buildTurkishInput() {
    final borderColor = _borderColorFor(
      submitted: _turkishSubmitted,
      correct: _turkishCorrect,
    );

    return TextField(
      controller: _turkishController,
      enabled: !_turkishSubmitted,
      textInputAction: TextInputAction.done,
      style: const TextStyle(
        color: _primaryText,
        fontWeight: FontWeight.w500,
      ),
      decoration: _inputDecoration(
        labelText: 'Turkish',
        hintText: 'Write the meaning in Turkish',
        borderColor: borderColor,
        suffix: _buildSuffixResultIcon(
          show: _turkishSubmitted,
          correct: _turkishCorrect == true,
        ),
      ),
      onSubmitted: (_) => _submitTurkish(),
    );
  }

  Widget _buildResultRow(bool? isCorrect) {
    final correct = isCorrect == true;
    final color = correct ? _correct : _wrong;

    return AnimatedOpacity(
      opacity: isCorrect == null ? 0 : 1,
      duration: const Duration(milliseconds: 180),
      child: Row(
        children: [
          Icon(
            correct ? Icons.check_circle : Icons.cancel,
            color: color,
          ),
          const SizedBox(width: 8),
          Text(
            correct ? 'Correct' : 'Wrong',
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }

  Color _borderColorFor({required bool submitted, required bool? correct}) {
    if (!submitted || correct == null) return Colors.transparent;
    return correct ? _correct : _wrong;
  }

  InputDecoration _inputDecoration({
    required String labelText,
    required String hintText,
    required Color borderColor,
    required Widget suffix,
  }) {
    const radius = 12.0;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: borderColor, width: 1.4),
    );

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      filled: true,
      fillColor: _surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: const TextStyle(color: _secondaryText),
      labelStyle: const TextStyle(color: _secondaryText),
      suffixIcon: suffix,
      enabledBorder: border.copyWith(
        borderSide: BorderSide(
          color: borderColor == Colors.transparent ? _surface2 : borderColor,
          width: 1.2,
        ),
      ),
      focusedBorder: border.copyWith(
        borderSide: BorderSide(
          color: borderColor == Colors.transparent ? _accent : borderColor,
          width: 1.6,
        ),
      ),
      disabledBorder: border.copyWith(
        borderSide: BorderSide(
          color: borderColor == Colors.transparent ? _surface2 : borderColor,
          width: 1.2,
        ),
      ),
    );
  }

  Widget _buildSuffixResultIcon({required bool show, required bool correct}) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, anim) {
        return FadeTransition(opacity: anim, child: child);
      },
      child: show
          ? Padding(
              key: ValueKey<String>(correct ? 'ok' : 'bad'),
              padding: const EdgeInsets.only(right: 6),
              child: Icon(
                correct ? Icons.check_circle : Icons.cancel,
                color: correct ? _correct : _wrong,
              ),
            )
          : const SizedBox.shrink(key: ValueKey<String>('empty')),
    );
  }

  Widget _buildCorrectAnswersCard(Scene scene) {
    final turkish = scene.turkishAnswers.isNotEmpty ? scene.turkishAnswers.first : '';

    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _surface2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Correct answers',
            style: TextStyle(
              color: _primaryText,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'English',
            style: TextStyle(color: _secondaryText, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            scene.englishSpoken,
            style: const TextStyle(
              color: _primaryText,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFF262626), height: 1),
          const SizedBox(height: 14),
          const Text(
            'Turkish',
            style: TextStyle(color: _secondaryText, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            turkish,
            style: const TextStyle(
              color: _primaryText,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton() {
    final isLast = _currentSceneIndex >= _scenes.length - 1;
    final disabled = isLast || _advanceInProgress;

    return SizedBox(
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _accent,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ).copyWith(
          overlayColor: const WidgetStatePropertyAll(Colors.black12),
        ),
        onPressed: disabled
            ? null
            : () async {
                if (_advanceInProgress) return;

                setState(() {
                  _advanceInProgress = true;
                });

                final nextIndex = _currentSceneIndex + 1;
                if (nextIndex >= _scenes.length) {
                  setState(() {
                    _advanceInProgress = false;
                  });
                  return;
                }

                await widget.stats.incrementSolvedClip();
                await widget.stats.markClipSolved();
                widget.onStatsChanged();

                if (!widget.stats.canSolveToday()) {
                  if (!mounted) return;
                  setState(() {
                    _advanceInProgress = false;
                  });
                  return;
                }

                setState(() {
                  _currentSceneIndex = nextIndex;
                  _englishController.clear();
                  _turkishController.clear();
                  _englishSubmitted = false;
                  _turkishSubmitted = false;
                  _englishCorrect = null;
                  _turkishCorrect = null;
                  _advanceInProgress = false;
                });

                await _initVideoForCurrentScene();
              },
        child: const Text(
          'Next',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

*/

import 'dart:async';

import 'package:flutter/material.dart';

import 'ads_service.dart';
import 'admin_settings_service.dart';
import 'content_store.dart';
import 'paywall_screen.dart';
import 'purchase_service.dart';
import 'sentence_item.dart';
import 'stats_service.dart';
import 'tts_service.dart';

class SolveScreen extends StatefulWidget {
  final StatsService stats;
  final PurchaseService purchases;
  final AdsService ads;
  final ContentStore store;
  final VoidCallback onStatsChanged;

  final String category; // general | professional
  final String? level; // basic | intermediate | hard
  final String? profession; // doctor | lawyer | engineer | psychologist | developer

  const SolveScreen({
    super.key,
    required this.stats,
    required this.purchases,
    required this.ads,
    required this.store,
    required this.onStatsChanged,
    required this.category,
    required this.level,
    required this.profession,
  });

  @override
  State<SolveScreen> createState() => _SolveScreenV2State();
}

enum _AvatarState {
  idle,
  talk1,
  talk2,
}

class _SolveScreenV2State extends State<SolveScreen> {
  static const Color _bg = Color(0xFF0E0E0E);
  static const Color _primaryText = Color(0xFFFFFFFF);
  static const Color _secondaryText = Color(0xFF9E9E9E);
  static const Color _correct = Color(0xFF2ECC71);
  static const Color _wrong = Color(0xFFE74C3C);
  static const Color _accent = Color(0xFFF5C542);
  static const Color _surface = Color(0xFF161616);
  static const Color _surface2 = Color(0xFF1C1C1C);

  final TtsService _tts = TtsService();
  Timer? _avatarTimer;
  _AvatarState _avatarState = _AvatarState.idle;

  String _avatarSet = 'default';

  bool _loading = true;
  String? _loadError;
  List<SentenceItem> _items = const [];
  int _index = 0;

  int _listensRemaining = 0;

  final TextEditingController _englishController = TextEditingController();
  final TextEditingController _turkishController = TextEditingController();
  final FocusNode _englishFocus = FocusNode();
  final FocusNode _turkishFocus = FocusNode();

  bool _englishSubmitted = false;
  bool _turkishSubmitted = false;
  bool? _englishCorrect;
  bool? _turkishCorrect;
  bool _advanceInProgress = false;

  @override
  void initState() {
    super.initState();
    _tts.onStart = _onTtsStart;
    _tts.onComplete = _onTtsStop;
    _tts.onError = _onTtsStop;
    _init();
  }

  Future<void> _init() async {
    await _tts.init();
    final set = await AdminSettingsService.getAvatarSet();
    if (mounted) {
      setState(() {
        _avatarSet = set;
      });
    }
    await _loadItems();
  }

  @override
  void dispose() {
    _avatarTimer?.cancel();
    _tts.stop();
    _englishController.dispose();
    _turkishController.dispose();
    _englishFocus.dispose();
    _turkishFocus.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    try {
      final filtered = await widget.store.getMergedItems(
        category: widget.category,
        level: widget.level,
        profession: widget.profession,
      );
      if (!mounted) return;

      if (filtered.isEmpty) {
        setState(() {
          _loading = false;
          _loadError = 'No content found.';
          _items = const [];
        });
        return;
      }

      setState(() {
        _items = filtered;
        _index = 0;
        _loading = false;
        _loadError = null;
      });

      _resetForCurrentItem();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Failed to load content.';
        _items = const [];
      });
    }
  }

  SentenceItem? get _currentItem {
    if (_index < 0 || _index >= _items.length) return null;
    return _items[_index];
  }

  void _resetForCurrentItem() {
    final item = _currentItem;
    if (item == null) return;

    setState(() {
      _listensRemaining = item.listenLimit;
      _englishController.clear();
      _turkishController.clear();
      _englishSubmitted = false;
      _turkishSubmitted = false;
      _englishCorrect = null;
      _turkishCorrect = null;
      _advanceInProgress = false;
      _avatarState = _AvatarState.idle;
    });
  }

  void _onTtsStart() {
    _avatarTimer?.cancel();
    setState(() {
      _avatarState = _AvatarState.talk1;
    });

    _avatarTimer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      if (!mounted) return;
      setState(() {
        _avatarState = _avatarState == _AvatarState.talk1 ? _AvatarState.talk2 : _AvatarState.talk1;
      });
    });
  }

  void _onTtsStop() {
    _avatarTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _avatarState = _AvatarState.idle;
    });
  }

  String _normalize(String input) {
    final lowered = input.toLowerCase();
    final noPunct = lowered.replaceAll(RegExp(r"[\?\.!,'\"]"), '');
    final collapsedSpaces = noPunct.replaceAll(RegExp(r'\s+'), ' ');
    return collapsedSpaces.trim();
  }

  bool _isAccepted(String raw, List<String> accepted) {
    final normalized = _normalize(raw);
    for (final answer in accepted) {
      if (normalized == _normalize(answer)) return true;
    }
    return false;
  }

  Future<void> _playTts() async {
    final item = _currentItem;
    if (item == null) return;
    if (_tts.isSpeaking) {
      await _tts.stop();
      return;
    }
    if (_listensRemaining <= 0) return;

    setState(() {
      _listensRemaining -= 1;
    });

    await _tts.speak(item.textEn);
  }

  Future<void> _watchAdForListen() async {
    if (!widget.stats.adsEnabled) return;
    if (_tts.isSpeaking) return;
    if (_englishFocus.hasFocus || _turkishFocus.hasFocus) return;
    if (_englishSubmitted || _turkishSubmitted) return;

    await widget.ads.showRewardedForExtraListen(
      enabled: widget.stats.adsEnabled,
      onReward: () {
        if (!mounted) return;
        setState(() {
          _listensRemaining += 1;
        });
      },
    );
  }

  void _submitEnglish() {
    if (_englishSubmitted) return;
    final item = _currentItem;
    if (item == null) return;

    final correct = _isAccepted(_englishController.text, item.acceptedEn);
    setState(() {
      _englishSubmitted = true;
      _englishCorrect = correct;
    });

    widget.stats.incrementEnglish(correct: correct);
    widget.onStatsChanged();
  }

  void _submitTurkish() {
    if (!_englishSubmitted || _turkishSubmitted) return;
    final item = _currentItem;
    if (item == null) return;

    final correct = _isAccepted(_turkishController.text, item.acceptedTr);
    setState(() {
      _turkishSubmitted = true;
      _turkishCorrect = correct;
    });

    widget.stats.incrementTurkish(correct: correct);
    widget.onStatsChanged();
  }

  Future<void> _next() async {
    if (_advanceInProgress) return;
    if (!(_englishSubmitted && _turkishSubmitted)) return;

    setState(() {
      _advanceInProgress = true;
    });

    await _tts.stop();

    await widget.stats.incrementSolvedClip();
    await widget.stats.markClipSolved();
    widget.onStatsChanged();

    await widget.ads.recordCompletedSentenceAndMaybeShowInterstitial(
      enabled: widget.stats.adsEnabled,
    );

    if (widget.stats.isFree && !widget.stats.canSolveToday()) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PaywallScreen(
            purchases: widget.purchases,
            mode: PaywallMode.dailyLimit,
          ),
        ),
      );
      return;
    }

    final nextIndex = _index + 1;
    if (nextIndex >= _items.length) {
      if (!mounted) return;
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _index = nextIndex;
    });

    _resetForCurrentItem();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stats.isFree && !widget.stats.canSolveToday()) {
      return PaywallScreen(purchases: widget.purchases, mode: PaywallMode.dailyLimit);
    }

    if (_loading) {
      return const Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_loadError != null) {
      return Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          title: const Text('Solve', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        body: SafeArea(
          child: Center(child: Text(_loadError!, style: const TextStyle(color: _secondaryText))),
        ),
      );
    }

    final item = _currentItem;
    if (item == null) {
      return Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          title: const Text('Solve', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        body: const SafeArea(
          child: Center(child: Text('No item to show.', style: TextStyle(color: _secondaryText))),
        ),
      );
    }

    final bothSubmitted = _englishSubmitted && _turkishSubmitted;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text('Solve', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAvatarCard(),
              const SizedBox(height: 12),
              _buildListenRow(item),
              const SizedBox(height: 16),
              _buildEnglishInput(item),
              const SizedBox(height: 14),
              if (_englishSubmitted) _buildTurkishInput(item),
              if (bothSubmitted) ...[
                const SizedBox(height: 18),
                _buildCorrectAnswersCard(item),
                const SizedBox(height: 16),
                _buildNextButton(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarCard() {
    final asset = switch (_avatarState) {
      _AvatarState.idle => 'assets/avatars/${_avatarSet}_idle.png',
      _AvatarState.talk1 => 'assets/avatars/${_avatarSet}_talk_1.png',
      _AvatarState.talk2 => 'assets/avatars/${_avatarSet}_talk_2.png',
    };

    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _surface2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: Center(
              child: Image.asset(
                asset,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) {
                  return const Icon(Icons.face, color: _secondaryText, size: 72);
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _surface2,
                foregroundColor: _primaryText,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ).copyWith(
                overlayColor: const WidgetStatePropertyAll(Colors.white12),
              ),
              onPressed: (_listensRemaining <= 0) ? null : _playTts,
              child: Text(
                _tts.isSpeaking ? 'Stop' : 'Listen',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListenRow(SentenceItem item) {
    final dotsTotal = item.listenLimit;
    final filled = _listensRemaining.clamp(0, dotsTotal);

    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(dotsTotal, (i) {
              final on = i < filled;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(
                  Icons.circle,
                  size: 10,
                  color: on ? _accent : _surface2,
                ),
              );
            }),
          ),
        ),
        if (widget.stats.adsEnabled && _listensRemaining == 0)
          TextButton(
            onPressed: (_tts.isSpeaking || _englishFocus.hasFocus || _turkishFocus.hasFocus)
                ? null
                : _watchAdForListen,
            child: const Text(
              'Watch 1 ad → +1 listen',
              style: TextStyle(
                color: _accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEnglishInput(SentenceItem item) {
    final borderColor = _borderColorFor(submitted: _englishSubmitted, correct: _englishCorrect);
    return TextField(
      controller: _englishController,
      focusNode: _englishFocus,
      enabled: !_englishSubmitted,
      textInputAction: TextInputAction.done,
      style: const TextStyle(color: _primaryText, fontWeight: FontWeight.w500),
      decoration: _inputDecoration(
        labelText: 'English',
        hintText: 'Type what you heard (English)',
        borderColor: borderColor,
        suffix: _buildSuffixResultIcon(show: _englishSubmitted, correct: _englishCorrect == true),
      ),
      onSubmitted: (_) => _submitEnglish(),
    );
  }

  Widget _buildTurkishInput(SentenceItem item) {
    final borderColor = _borderColorFor(submitted: _turkishSubmitted, correct: _turkishCorrect);
    return TextField(
      controller: _turkishController,
      focusNode: _turkishFocus,
      enabled: !_turkishSubmitted,
      textInputAction: TextInputAction.done,
      style: const TextStyle(color: _primaryText, fontWeight: FontWeight.w500),
      decoration: _inputDecoration(
        labelText: 'Turkish',
        hintText: 'Write the meaning in Turkish',
        borderColor: borderColor,
        suffix: _buildSuffixResultIcon(show: _turkishSubmitted, correct: _turkishCorrect == true),
      ),
      onSubmitted: (_) => _submitTurkish(),
    );
  }

  Color _borderColorFor({required bool submitted, required bool? correct}) {
    if (!submitted || correct == null) return Colors.transparent;
    return correct ? _correct : _wrong;
  }

  InputDecoration _inputDecoration({
    required String labelText,
    required String hintText,
    required Color borderColor,
    required Widget suffix,
  }) {
    const radius = 12.0;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: borderColor, width: 1.4),
    );

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      filled: true,
      fillColor: _surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: const TextStyle(color: _secondaryText),
      labelStyle: const TextStyle(color: _secondaryText),
      suffixIcon: suffix,
      enabledBorder: border.copyWith(
        borderSide: BorderSide(
          color: borderColor == Colors.transparent ? _surface2 : borderColor,
          width: 1.2,
        ),
      ),
      focusedBorder: border.copyWith(
        borderSide: BorderSide(
          color: borderColor == Colors.transparent ? _accent : borderColor,
          width: 1.6,
        ),
      ),
      disabledBorder: border.copyWith(
        borderSide: BorderSide(
          color: borderColor == Colors.transparent ? _surface2 : borderColor,
          width: 1.2,
        ),
      ),
    );
  }

  Widget _buildSuffixResultIcon({required bool show, required bool correct}) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, anim) {
        return FadeTransition(opacity: anim, child: child);
      },
      child: show
          ? Padding(
              key: ValueKey<String>(correct ? 'ok' : 'bad'),
              padding: const EdgeInsets.only(right: 6),
              child: Icon(
                correct ? Icons.check_circle : Icons.cancel,
                color: correct ? _correct : _wrong,
              ),
            )
          : const SizedBox.shrink(key: ValueKey<String>('empty')),
    );
  }

  Widget _buildCorrectAnswersCard(SentenceItem item) {
    final turkish = item.acceptedTr.isNotEmpty ? item.acceptedTr.first : '';

    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _surface2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Correct answers',
            style: TextStyle(
              color: _primaryText,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'English',
            style: TextStyle(color: _secondaryText, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            item.textEn,
            style: const TextStyle(
              color: _primaryText,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFF262626), height: 1),
          const SizedBox(height: 14),
          const Text(
            'Turkish',
            style: TextStyle(color: _secondaryText, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            turkish,
            style: const TextStyle(
              color: _primaryText,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton() {
    final disabled = _advanceInProgress;

    return SizedBox(
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _accent,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ).copyWith(
          overlayColor: const WidgetStatePropertyAll(Colors.black12),
        ),
        onPressed: disabled ? null : _next,
        child: disabled
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.black,
                ),
              )
            : const Text('Next', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}
