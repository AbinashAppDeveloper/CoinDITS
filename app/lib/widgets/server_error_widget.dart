import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ServerErrorWidget extends StatelessWidget {
  final int? statusCode;
  final String? message;
  final VoidCallback? onRetry;

  const ServerErrorWidget({
    super.key,
    this.statusCode,
    this.message,
    this.onRetry,
  });

  String get _title {
    switch (statusCode) {
      case 400:
        return 'Bad Request';
      case 401:
        return 'Unauthorized';
      case 403:
        return 'Access Forbidden';
      case 404:
        return 'Not Found';
      case 405:
        return 'Method Not Allowed';
      case 408:
        return 'Request Timeout';
      case 429:
        return 'Too Many Requests';
      case 500:
        return 'Internal Server Error';
      case 502:
        return 'Bad Gateway';
      case 503:
        return 'Service Unavailable';
      case 504:
        return 'Gateway Timeout';
      default:
        return statusCode == null
            ? 'Connection Problem'
            : 'Something Went Wrong';
    }
  }

  String get _description {
    switch (statusCode) {
      case 400:
        return 'The server could not understand your request.';
      case 401:
        return 'Your request is not authorized.';
      case 403:
        return 'You do not have permission to access this resource.';
      case 404:
        return 'The requested resource could not be found.';
      case 405:
        return 'This request method is not supported by the server.';
      case 408:
        return 'The server took too long to respond.';
      case 429:
        return 'Too many requests. Please wait before trying again.';
      case 500:
        return 'Something went wrong on the server.';
      case 502:
        return 'The server received an invalid response.';
      case 503:
        return 'The service is temporarily unavailable.';
      case 504:
        return 'The server did not respond in time.';
      default:
        return 'Please check your internet connection and try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    const yellow = Color(0xFFF0B90B);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 170,
              width: 170,
              child: Lottie.asset(
                'assets/animations/Error.json',
                repeat: true,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 16),

            if (statusCode != null)
              Text(
                'HTTP $statusCode',
                style: const TextStyle(
                  color: Color(0xFFF6465D),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),

            const SizedBox(height: 8),

            Text(
              _title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              message?.isNotEmpty == true ? message! : _description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
                height: 1.5,
              ),
            ),

            if (onRetry != null) ...[
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: yellow,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
