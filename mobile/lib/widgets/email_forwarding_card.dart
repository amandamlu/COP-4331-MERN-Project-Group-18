import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EmailForwardingCard extends StatelessWidget {
  final String? address;
  final bool loading;
  final String? error;
  final VoidCallback onRetry;

  const EmailForwardingCard({
    super.key,
    this.address,
    required this.loading,
    this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.forward_to_inbox),
                SizedBox(width: 8),
                Text(
                  'Forward Application Emails',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Forward job application emails to this address '
              'to automatically import them.',
            ),
            const SizedBox(height: 14),
            if (loading)
              const Center(child: CircularProgressIndicator())
            else if (error != null)
              Row(
                children: [
                  Expanded(child: Text(error!)),
                  IconButton(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      address ?? 'Unavailable',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy address',
                    icon: const Icon(Icons.copy),
                    onPressed: address == null
                        ? null
                        : () async {
                            await Clipboard.setData(
                              ClipboardData(text: address!),
                            );

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Forwarding address copied',
                                  ),
                                ),
                              );
                            }
                          },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}