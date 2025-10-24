import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_constants.dart';
import '../error/failures.dart';
import 'package:dartz/dartz.dart';

class ApiService {
  final http.Client client;

  ApiService({required this.client});

  Future<Either<Failure, Map<String, dynamic>>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await client.post(
        Uri.parse(ApiConstants.baseUrl + endpoint),
        body: json.encode(body),
        headers: headers ?? {'Content-Type': 'application/json'},
      );

      final responseBody = json.decode(response.body);
      
      if ((response.statusCode == 200 || response.statusCode == 201) && responseBody['status'] != false) {
        return Right(responseBody);
      } else {
        return Left(ServerFailure(
          message: json.decode(response.body)['message'] ?? 'Server Error',
        ));
      }
    } catch (e) {
      return Left(NetworkFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Map<String, dynamic>>> get(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await client.get(
        Uri.parse(ApiConstants.baseUrl + endpoint),
        headers: headers ?? {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return Right(json.decode(response.body));
      } else {
        return Left(ServerFailure(
          message: json.decode(response.body)['message'] ?? 'Server Error',
        ));
      }
    } catch (e) {
      return Left(NetworkFailure(message: e.toString()));
    }
  }
}
