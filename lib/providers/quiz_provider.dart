import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/room_model.dart';
import '../models/question_model.dart';
import '../models/participant_model.dart';
import '../models/buzzer_log_model.dart';

class QuizProvider with ChangeNotifier {
  final SupabaseClient _client = Supabase.instance.client;

  RoomModel? _currentRoom;
  List<QuestionModel> _questions = [];
  List<ParticipantModel> _participants = [];
  List<BuzzerLogModel> _buzzerLogs = [];
  QuestionModel? _currentQuestion;
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasBeenKicked = false;

  // Realtime channels
  RealtimeChannel? _roomChannel;
  RealtimeChannel? _participantsChannel;
  RealtimeChannel? _buzzerLogsChannel;

  // Set of participant user IDs who have already attempted the current question
  final Set<String> _skippedUserIds = {};

  // Getters
  RoomModel? get currentRoom => _currentRoom;
  List<QuestionModel> get questions => _questions;
  List<ParticipantModel> get participants => _participants;
  List<BuzzerLogModel> get buzzerLogs => _buzzerLogs;
  QuestionModel? get currentQuestion => _currentQuestion;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Set<String> get skippedUserIds => _skippedUserIds;
  bool get hasBeenKicked => _hasBeenKicked;

  bool get isHost => _currentRoom?.hostId == _client.auth.currentUser?.id;

  String? get currentUserId => _client.auth.currentUser?.id;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // --- Profile / Role Selection ---
  Future<void> updateUserRole(String role) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      await _client.from('user_profiles').update({'role': role}).eq('user_id', userId);
    } catch (e) {
      debugPrint('Error updating role: $e');
    }
  }

  // --- Host Functions ---

  // Create Room
  Future<String?> createRoom(String roomName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final hostId = _client.auth.currentUser?.id;
      if (hostId == null) throw Exception("User not authenticated");

      // Generate a unique 6-digit room code
      final random = Random();
      String code = '';
      bool codeUnique = false;
      while (!codeUnique) {
        code = (100000 + random.nextInt(900000)).toString();
        final existing = await _client
            .from('rooms')
            .select('id')
            .eq('code', code)
            .maybeSingle();
        if (existing == null) {
          codeUnique = true;
        }
      }

      // Update role to host
      await updateUserRole('host');

      // Insert Room
      final response = await _client.from('rooms').insert({
        'code': code,
        'host_id': hostId,
        'name': roomName,
        'status': 'waiting',
        'current_question_index': 0,
        'buzzer_locked': false,
        'answer_submitted': false,
      }).select().single();

      _currentRoom = RoomModel.fromJson(response);
      _questions = [];
      _participants = [];
      _buzzerLogs = [];
      _skippedUserIds.clear();

      // Subscribe to real-time events for this room
      await subscribeToRoom(currentRoom!.id);

      _isLoading = false;
      notifyListeners();
      return code;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Create Room and Seed Questions from a template
  Future<String?> createRoomWithQuestions(
    String roomName,
    List<Map<String, dynamic>> defaultQuestions,
  ) async {
    final code = await createRoom(roomName);
    if (code == null || _currentRoom == null) return null;

    try {
      for (final q in defaultQuestions) {
        await _client.from('questions').insert({
          'room_id': _currentRoom!.id,
          'pertanyaan': q['pertanyaan'] as String,
          'pilihan_a': q['pilihan_a'] as String,
          'pilihan_b': q['pilihan_b'] as String,
          'pilihan_c': q['pilihan_c'] as String,
          'pilihan_d': q['pilihan_d'] as String,
          'jawaban_benar': q['jawaban_benar'] as String,
          'poin': q['poin'] as int? ?? 10,
        });
      }
      await loadQuestions(_currentRoom!.id);
      return code;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan soal kuis: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  // Question CRUD
  Future<void> loadQuestions(String roomId) async {
    try {
      final response = await _client
          .from('questions')
          .select()
          .eq('room_id', roomId)
          .order('created_at', ascending: true);
      
      _questions = (response as List).map((q) => QuestionModel.fromJson(q)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading questions: $e');
    }
  }

  Future<bool> addQuestion({
    required String roomId,
    required String pertanyaan,
    required String pilihanA,
    required String pilihanB,
    required String pilihanC,
    required String pilihanD,
    required String jawabanBenar,
    required int poin,
  }) async {
    try {
      await _client.from('questions').insert({
        'room_id': roomId,
        'pertanyaan': pertanyaan,
        'pilihan_a': pilihanA,
        'pilihan_b': pilihanB,
        'pilihan_c': pilihanC,
        'pilihan_d': pilihanD,
        'jawaban_benar': jawabanBenar,
        'poin': poin,
      });
      await loadQuestions(roomId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateQuestion({
    required String questionId,
    required String roomId,
    required String pertanyaan,
    required String pilihanA,
    required String pilihanB,
    required String pilihanC,
    required String pilihanD,
    required String jawabanBenar,
    required int poin,
  }) async {
    try {
      await _client.from('questions').update({
        'pertanyaan': pertanyaan,
        'pilihan_a': pilihanA,
        'pilihan_b': pilihanB,
        'pilihan_c': pilihanC,
        'pilihan_d': pilihanD,
        'jawaban_benar': jawabanBenar,
        'poin': poin,
      }).eq('id', questionId);
      await loadQuestions(roomId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteQuestion(String questionId, String roomId) async {
    try {
      await _client.from('questions').delete().eq('id', questionId);
      await loadQuestions(roomId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Start Kuis
  Future<void> startQuiz() async {
    if (_currentRoom == null || _questions.isEmpty) return;

    try {
      _currentQuestion = _questions.first;
      _skippedUserIds.clear();

      await _client.from('rooms').update({
        'status': 'active',
        'current_question_id': _currentQuestion!.id,
        'current_question_index': 0,
        'buzzer_locked': false,
        'buzzer_winner_id': null,
        'buzzer_winner_name': null,
        'answer_submitted': false,
        'answer_correct': null,
      }).eq('id', _currentRoom!.id);
    } catch (e) {
      debugPrint('Error starting quiz: $e');
    }
  }

  // Go to Next Question
  Future<void> nextQuestion() async {
    if (_currentRoom == null) return;

    final nextIndex = _currentRoom!.currentQuestionIndex + 1;
    if (nextIndex >= _questions.length) {
      // Quiz finished
      await finishQuiz();
      return;
    }

    try {
      _currentQuestion = _questions[nextIndex];
      _skippedUserIds.clear();

      await _client.from('rooms').update({
        'current_question_id': _currentQuestion!.id,
        'current_question_index': nextIndex,
        'buzzer_locked': false,
        'buzzer_winner_id': null,
        'buzzer_winner_name': null,
        'answer_submitted': false,
        'answer_correct': null,
      }).eq('id', _currentRoom!.id);
    } catch (e) {
      debugPrint('Error loading next question: $e');
    }
  }

  // Force Unlock Buzzer (Reset buzzer for the current question so people can press again)
  Future<void> unlockBuzzer() async {
    if (_currentRoom == null) return;

    try {
      await _client.from('rooms').update({
        'buzzer_winner_id': null,
        'buzzer_winner_name': null,
        'buzzer_locked': false,
        'answer_submitted': false,
        'answer_correct': null,
      }).eq('id', _currentRoom!.id);
    } catch (e) {
      debugPrint('Error unlocking buzzer: $e');
    }
  }

  // Pass buzzer to the next fastest participant
  Future<void> passToNextFastest() async {
    if (_currentRoom == null || _currentQuestion == null) return;

    // Add current buzzer winner to skip list if exists
    if (_currentRoom!.buzzerWinnerId != null) {
      _skippedUserIds.add(_currentRoom!.buzzerWinnerId!);
    }

    try {
      final response = await _client.rpc('pass_buzzer_to_next', params: {
        'p_room_id': _currentRoom!.id,
        'p_question_id': _currentQuestion!.id,
        'p_exclude_user_ids': _skippedUserIds.toList(),
      });

      debugPrint('Pass buzzer response: $response');
    } catch (e) {
      debugPrint('Error passing buzzer: $e');
    }
  }

  // Finish Quiz
  Future<void> finishQuiz() async {
    if (_currentRoom == null) return;

    try {
      await _client.from('rooms').update({
        'status': 'finished',
        'current_question_id': null,
        'buzzer_locked': true,
        'buzzer_winner_id': null,
        'buzzer_winner_name': null,
      }).eq('id', _currentRoom!.id);
    } catch (e) {
      debugPrint('Error finishing quiz: $e');
    }
  }

  // Kick Participant
  Future<void> kickParticipant(String userId) async {
    if (_currentRoom == null) return;
    await _client
        .from('participants')
        .delete()
        .eq('room_id', _currentRoom!.id)
        .eq('user_id', userId);
    // Refresh list immediately for snappy Host UI
    await _loadParticipants(_currentRoom!.id);
  }

  // --- Participant Functions ---

  // Join Room
  Future<bool> joinRoom(String code) async {
    _isLoading = true;
    _errorMessage = null;
    _hasBeenKicked = false;
    notifyListeners();

    try {
      // Find room by code
      final roomData = await _client
          .from('rooms')
          .select()
          .eq('code', code)
          .maybeSingle();

      if (roomData == null) {
        throw Exception("Room code not found!");
      }

      final room = RoomModel.fromJson(roomData);
      if (room.status == 'finished') {
        throw Exception("Quiz in this room has already finished!");
      }

      final userId = _client.auth.currentUser?.id;
      final email = _client.auth.currentUser?.email;
      if (userId == null) throw Exception("User not authenticated");

      // Update role to participant
      await updateUserRole('participant');

      // Fetch user profile to get username
      final profile = await _client
          .from('user_profiles')
          .select('username')
          .eq('user_id', userId)
          .maybeSingle();
      final username = profile?['username'] ?? email?.split('@').first ?? 'Player';

      // Check if participant already exists in the room
      final existingParticipant = await _client
          .from('participants')
          .select()
          .eq('room_id', room.id)
          .eq('user_id', userId)
          .maybeSingle();

      if (existingParticipant == null) {
        // Insert new participant
        await _client.from('participants').insert({
          'room_id': room.id,
          'user_id': userId,
          'username': username,
          'score': 0,
        });
      } else {
        // Update existing participant (reset score to 0)
        await _client.from('participants').update({
          'username': username,
          'score': 0,
        }).eq('room_id', room.id).eq('user_id', userId);
      }

      _currentRoom = room;
      _questions = [];
      _participants = [];
      _buzzerLogs = [];
      _skippedUserIds.clear();

      // Load questions for the room so participant can display them
      await loadQuestions(room.id);

      // Subscribe to real-time events
      await subscribeToRoom(room.id);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Press Buzzer
  Future<bool> pressBuzzer() async {
    if (_currentRoom == null || _currentQuestion == null) return false;

    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return false;

      // Fetch user profile username
      final profile = await _client
          .from('user_profiles')
          .select('username')
          .eq('user_id', userId)
          .maybeSingle();
      final username = profile?['username'] ?? 'Player';

      // Call postgres RPC for atomic check and winner allocation
      final bool success = await _client.rpc('press_buzzer', params: {
        'p_room_id': _currentRoom!.id,
        'p_question_id': _currentQuestion!.id,
        'p_user_id': userId,
        'p_username': username,
      });

      return success;
    } catch (e) {
      debugPrint('Error pressing buzzer: $e');
      return false;
    }
  }

  // Submit Answer
  Future<void> submitAnswer(String selectedOption) async {
    if (_currentRoom == null || _currentQuestion == null) return;

    final userId = _client.auth.currentUser?.id;
    if (userId == null || _currentRoom!.buzzerWinnerId != userId) return;

    final bool isCorrect = selectedOption.toUpperCase() == _currentQuestion!.jawabanBenar.toUpperCase();

    try {
      // 1. Update room state
      await _client.from('rooms').update({
        'answer_submitted': true,
        'answer_correct': isCorrect,
      }).eq('id', _currentRoom!.id);

      // 2. If correct, update player score
      if (isCorrect) {
        // Fetch current score
        final pData = await _client
            .from('participants')
            .select('score')
            .eq('room_id', _currentRoom!.id)
            .eq('user_id', userId)
            .single();
        final currentScore = pData['score'] as int? ?? 0;
        final newScore = currentScore + _currentQuestion!.poin;

        await _client.from('participants').update({
          'score': newScore,
        }).eq('room_id', _currentRoom!.id).eq('user_id', userId);
      }
    } catch (e) {
      debugPrint('Error submitting answer: $e');
    }
  }

  // --- Real-time Subscriptions ---

  Future<void> subscribeToRoom(String roomId) async {
    // Unsubscribe from existing channels first
    unsubscribeFromRoom();

    debugPrint('Subscribing to real-time for room: $roomId');

    // Fetch initial room data to make sure it is populated
    try {
      final response = await _client
          .from('rooms')
          .select()
          .eq('id', roomId)
          .maybeSingle();
      if (response != null) {
        _currentRoom = RoomModel.fromJson(response);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching initial room data: $e');
    }

    // 1. Room Channel - listen to updates to current room status, question index, buzzer winner, etc.
    _roomChannel = _client
        .channel('room:$roomId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'rooms',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: roomId,
          ),
          callback: (payload) {
            debugPrint('Room updated payload received');
            _currentRoom = RoomModel.fromJson(payload.newRecord);
            
            // Synced current question
            final qId = _currentRoom!.currentQuestionId;
            if (qId != null) {
              final match = _questions.where((q) => q.id == qId);
              if (match.isNotEmpty) {
                _currentQuestion = match.first;
              }
            } else {
              _currentQuestion = null;
            }
            notifyListeners();
          },
        )
        .subscribe();

    // 2. Participants Channel - listen to participants list changes (joining, score changes, kicks)
    _participantsChannel = _client
        .channel('participants:$roomId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'participants',
          callback: (payload) async {
            debugPrint('Participants updated');
            // Refresh list from DB
            _loadParticipants(roomId);
          },
        )
        .subscribe();

    // 3. Buzzer Logs Channel - listen to logs to see buzzer tap order
    _buzzerLogsChannel = _client
        .channel('buzzer_logs:$roomId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'buzzer_logs',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_id',
            value: roomId,
          ),
          callback: (payload) {
            debugPrint('Buzzer logs updated');
            _loadBuzzerLogs(roomId);
          },
        )
        .subscribe();

    // Perform initial loading
    _loadParticipants(roomId);
    _loadBuzzerLogs(roomId);
  }

  Future<void> _loadParticipants(String roomId) async {
    try {
      final response = await _client
          .from('participants')
          .select()
          .eq('room_id', roomId)
          .order('score', ascending: false);

      _participants = (response as List).map((p) => ParticipantModel.fromJson(p)).toList();
      
      // Check if current user has been kicked
      final userId = _client.auth.currentUser?.id;
      if (userId != null && _currentRoom != null && !isHost) {
        final hasMe = _participants.any((p) => p.userId == userId);
        if (!hasMe) {
          _hasBeenKicked = true;
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading participants: $e');
    }
  }

  Future<void> _loadBuzzerLogs(String roomId) async {
    if (_currentQuestion == null) return;
    try {
      final response = await _client
          .from('buzzer_logs')
          .select()
          .eq('room_id', roomId)
          .eq('question_id', _currentQuestion!.id)
          .order('pressed_at', ascending: true);

      _buzzerLogs = (response as List).map((b) => BuzzerLogModel.fromJson(b)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading buzzer logs: $e');
    }
  }

  void unsubscribeFromRoom() {
    if (_roomChannel != null) {
      _client.removeChannel(_roomChannel!);
      _roomChannel = null;
    }
    if (_participantsChannel != null) {
      _client.removeChannel(_participantsChannel!);
      _participantsChannel = null;
    }
    if (_buzzerLogsChannel != null) {
      _client.removeChannel(_buzzerLogsChannel!);
      _buzzerLogsChannel = null;
    }
  }

  Future<void> leaveRoom() async {
    final userId = _client.auth.currentUser?.id;
    if (_currentRoom != null && userId != null) {
      try {
        final isHost = _currentRoom!.hostId == userId;
        if (!isHost && _currentRoom!.status == 'waiting') {
          await _client
              .from('participants')
              .delete()
              .eq('room_id', _currentRoom!.id)
              .eq('user_id', userId);
        }
      } catch (e) {
        debugPrint('Error leaving room on DB: $e');
      }
    }

    unsubscribeFromRoom();
    _currentRoom = null;
    _questions = [];
    _participants = [];
    _buzzerLogs = [];
    _currentQuestion = null;
    _hasBeenKicked = false;
    notifyListeners();
  }

  @override
  void dispose() {
    unsubscribeFromRoom();
    super.dispose();
  }
}
