import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/article.dart';
import '../models/category.dart';
import '../models/dictionary_entry.dart';
import '../models/material_item.dart';
import '../models/quiz_question.dart';

class EarmeApi {
  EarmeApi._();
  static final EarmeApi instance = EarmeApi._();

  Dio get _dio => ApiClient.instance.dio;

  Future<List<Category>> getCategories({String? section}) async {
    final res = await _dio.get('/categories', queryParameters: {
      if (section != null) 'section': section,
    });
    final data = res.data['data'] as List<dynamic>;
    return data.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<DictionaryEntry>> getEntries({int? categoryId, String? search}) async {
    final res = await _dio.get('/dictionary-entries', queryParameters: {
      if (categoryId != null) 'category_id': categoryId,
      if (search != null && search.isNotEmpty) 'search': search,
      'per_page': 100,
    });
    final data = res.data['data'] as List<dynamic>;
    return data.map((e) => DictionaryEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<MaterialItem>> getMaterials() async {
    final res = await _dio.get('/materials');
    final data = res.data['data'] as List<dynamic>;
    return data.map((e) => MaterialItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<QuizQuestion>> getQuizQuestions() async {
    final res = await _dio.get('/quiz-questions');
    final data = res.data['data'] as List<dynamic>;
    return data.map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Article>> getArticles() async {
    final res = await _dio.get('/articles');
    final data = res.data['data'] as List<dynamic>;
    return data.map((e) => Article.fromJson(e as Map<String, dynamic>)).toList();
  }
}
