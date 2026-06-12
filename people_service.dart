import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../api_key.dart';
import '../models/people_model.dart';
import '../models/people_detail_model.dart';

class PeopleService {
  final baseUrl = "https://api.themoviedb.org/3/person";

  Future<PeopleModel> read() async {
    try {
      http.Response response = await http.get(
        Uri.parse("$baseUrl/popular?language=en-US&page=1&api_key=$apiKey"),
      );
      if (response.statusCode == 200) {
        return compute(peopleModelFromJson, response.body);
      } else {
        throw Exception("Error status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<PeopleDetail> get(String personID) async {
    try {
      http.Response response = await http.get(
        Uri.parse("$baseUrl/$personID?language=en-US&api_key=$apiKey"),
      );
      if (response.statusCode == 200) {
        return compute(peopleDetailFromJson, response.body);
      } else {
        throw Exception("Error status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}