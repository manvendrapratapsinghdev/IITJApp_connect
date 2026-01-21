import 'network_service/cache.dart';
import 'network_service/dio_api_client.dart';
import '../models/subject_detail.dart';
import '../models/note.dart' as NoteModel;
import '../constants/api_constants.dart';

class SubjectService {
  SubjectService();

  final DioApiClient _apiClient = DioApiClient.instance;

  Future<List<Map<String, dynamic>>> getSubjects({bool isForce = false}) async {
    try {
      final response = await DioApiClient.instance.get(
        ApiConstants.baseUrl + ApiConstants.subjectsEndpoint,
        cacheOptions:
            isForce ? ApiCacheConfigs.longTermForce : ApiCacheConfigs.longTerm,
      );

      if (response.success && response.data['subjects'] is List) {
        final subjects =
            List<Map<String, dynamic>>.from(response.data['subjects']);
        return subjects;
      }
      throw Exception(
          'Invalid response format. Expected success and subjects list');
    } catch (e) {
      throw Exception('Error fetching subjects: $e');
    }
  }

  Future<SubjectDetail> getSubjectDetail(int subjectId) async {
    try {
      final cacheOptions =
          ApiCacheConfigs.shortTerm; // Subject details rarely change
      final response = await _apiClient.get(
        ApiConstants.subjectDetailsEndpoint(subjectId.toString()),
        cacheOptions: cacheOptions,
      );

      if (response.success) {
        return SubjectDetail.fromJson(response.data['subject']);
      } else {
        throw Exception('Failed to load subject details: ${response.message}');
      }
    } catch (e) {
      throw Exception('Error fetching subject details: $e');
    }
  }

  /// Get all notes for a subject
  Future<List<NoteModel.Note>> getNotes(int subjectId,
      {bool isReload = false}) async {
    try {
      final response = await _apiClient.get(
          ApiConstants.subjectNotesEndpoint(subjectId),
          cacheOptions: isReload
              ? ApiCacheConfigs.shortTermForce
              : ApiCacheConfigs.shortTerm);

      if (response.isSuccessful && response.success) {
        final responseData = response.json!;
        // Extract the notes array from the response
        final List<dynamic> notesJson = responseData['notes'] ?? [];
        return notesJson.map((json) => NoteModel.Note.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load notes: ${response.message}');
      }
    } catch (e) {
      throw Exception('Error fetching notes: $e');
    }
  }

  /// Add a new note to a subject
  Future<String> addNote(int subjectId, String title, String link) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.subjectNotesEndpoint(subjectId),
        data: {
          'title': title,
          'link': link,
        },
      );

      if (!response.isSuccessful || !response.success) {
        throw Exception('Failed to add note: ${response.message}');
      }

      return response.message.isEmpty
          ? 'Note added successfully'
          : response.message;
    } catch (e) {
      throw Exception('Error adding note: $e');
    }
  }

  /// Delete a note from a subject
  Future<String> deleteNote(int subjectId, int noteId) async {
    try {
      final response = await _apiClient.delete(
        ApiConstants.deleteNoteEndpoint(subjectId, noteId),
      );

      if (!response.isSuccessful || !response.success) {
        throw Exception('Failed to delete note: ${response.message}');
      }

      return response.message.isEmpty
          ? 'Note deleted successfully'
          : response.message;
    } catch (e) {
      throw Exception('Error deleting note: $e');
    }
  }

  /// Update a note
  Future<String> updateNote(
      int subjectId, int noteId, String title, String link) async {
    try {
      final response = await _apiClient.put(
        ApiConstants.updateNoteEndpoint(subjectId, noteId),
        data: {
          'title': title,
          'link': link,
        },
      );

      if (!response.isSuccessful || !response.success) {
        throw Exception('Failed to update note: ${response.message}');
      }

      return response.message.isEmpty
          ? 'Note updated successfully'
          : response.message;
    } catch (e) {
      throw Exception('Error updating note: $e');
    }
  }
}
