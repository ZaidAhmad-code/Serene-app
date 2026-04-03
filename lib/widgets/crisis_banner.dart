import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants.dart';
import '../core/theme_ext.dart';

class CrisisBanner extends StatelessWidget {
  const CrisisBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context;
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.cDanger.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.cDanger.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: cs.cDanger, size: 18),
              const SizedBox(width: 8),
              Text(
                'Crisis Support',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: cs.cDanger,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'If you or someone you know is in crisis, please reach out immediately.',
            style: TextStyle(
                fontSize: 13, color: cs.cTextSecondary),
          ),
          const SizedBox(height: 12),
          ...CrisisContacts.contacts
              .map((c) => _ContactRow(contact: c)),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final Map<String, String> contact;
  const _ContactRow({required this.contact});

  @override
  Widget build(BuildContext context) {
    final cs = context;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          final type = contact['type'];
          final number = contact['number']!;
          final uri = type == 'call'
              ? Uri.parse('tel:$number')
              : Uri.parse('sms:$number');
          if (await canLaunchUrl(uri)) await launchUrl(uri);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: cs.cSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cs.cBorder),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: cs.cDanger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.phone_outlined,
                    size: 14, color: cs.cDanger),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact['name']!,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: cs.cTextPrimary),
                    ),
                    Text(
                      contact['desc']!,
                      style: TextStyle(
                          fontSize: 11, color: cs.cTextMuted),
                    ),
                  ],
                ),
              ),
              Text(
                contact['number']!,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cs.cDanger),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
