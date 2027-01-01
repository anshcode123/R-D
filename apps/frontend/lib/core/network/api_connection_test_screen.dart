import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../storage/token_storage.dart';
import 'api_client.dart';

class ApiConnectionTestScreen extends StatefulWidget {
  const ApiConnectionTestScreen({super.key});

  @override
  State<ApiConnectionTestScreen> createState() =>
      _ApiConnectionTestScreenState();
}

class _ApiConnectionTestScreenState
    extends State<ApiConnectionTestScreen> {
  late final ApiClient apiClient;

  bool isLoading = false;
  String status = 'Not tested';
  String message = 'Press the button to test API connection.';
  bool? isConnected;

  @override
  void initState() {
    super.initState();

    apiClient = ApiClient(TokenStorage());
  }

  Future<void> testConnection() async {
    setState(() {
      isLoading = true;
      status = 'Testing...';
      message = 'Connecting to the backend...';
      isConnected = null;
    });

    try {
      final response = await apiClient.get('/employees');

      if (!mounted) return;

      setState(() {
        isConnected = true;
        status = 'Connected';
        message =
            'Backend responded successfully. Status: ${response.statusCode}';
      });
    } on DioException catch (error) {
      if (!mounted) return;

      final responseCode = error.response?.statusCode;

      if (responseCode != null) {
        setState(() {
          isConnected = true;
          status = 'Backend reachable';
          message =
              'Backend responded with HTTP $responseCode. '
              'Authentication or permissions may be required.';
        });
      } else {
        setState(() {
          isConnected = false;
          status = 'Connection failed';
          message = error.message ?? 'Unable to reach backend.';
        });
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isConnected = false;
        status = 'Error';
        message = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    apiClient.dio.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = isConnected == true
        ? Colors.green
        : isConnected == false
            ? Colors.red
            : Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Connection Test'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_outlined,
                    size: 60,
                    color: color,
                  ),
                  const SizedBox(height: 20),

                  Text(
                    status,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    message,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed:
                          isLoading ? null : testConnection,
                      icon: isLoading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.wifi),
                      label: Text(
                        isLoading
                            ? 'Testing...'
                            : 'Test Connection',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}