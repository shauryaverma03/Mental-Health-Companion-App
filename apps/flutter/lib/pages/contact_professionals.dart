import 'package:flutter/material.dart';
import 'package:saathi/themes/app_theme.dart';

class ContactProfessionals extends StatelessWidget {
  const ContactProfessionals({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppTheme.standardAppBar('Contact Professionals'),
        body: Container(
          decoration:
              const BoxDecoration(gradient: AppTheme.backgroundGradient),
          child: const Center(
              child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Professional booking is not available in Saathi yet. Contact a qualified local healthcare professional directly. Saathi does not provide medical treatment or emergency monitoring.',
                    textAlign: TextAlign.center,
                  ))),
        ),
      );
}
