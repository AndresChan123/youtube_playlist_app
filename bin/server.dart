import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_cors_headers/shelf_cors_headers.dart';

void main() {
  final app = Router();

  app.get('/<path|.*>', (Request request, String path) async {
    final uri = Uri.parse('https://i.ytimg.com/$path');
    try {
      final response = await http.get(uri);
      return Response(
        response.statusCode,
        body: response.bodyBytes,
        headers: {
          HttpHeaders.contentTypeHeader:
              response.headers[HttpHeaders.contentTypeHeader] ?? 'image/jpeg',
        },
      );
    } catch (e) {
      print('Proxy error: $e');
      return Response.internalServerError(body: 'Proxy error: $e');
    }
  });

  final handler = const Pipeline().addMiddleware(corsHeaders()).addHandler(app);

  io.serve(handler, 'localhost', 8080).then((server) {
    print('Server listening on port ${server.port}');
  });
}