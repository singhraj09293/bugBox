import 'package:bug_box/core/utilities/validator.dart';
import 'package:bug_box/featues/feedback/presentation/media_collection_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/feedback_bloc.dart';
import 'bloc/feedback_event.dart';

class BugDescriptionScreen extends StatefulWidget {
  const BugDescriptionScreen({super.key});
  @override
  State<BugDescriptionScreen> createState() => _BugDescriptionScreenState();
}

class _BugDescriptionScreenState extends State<BugDescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _issue = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    _issue.dispose();
    _description.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    context.read<FeedbackBloc>().add(
      DescriptionSubmitted(
        issue: _issue.text.trim(),
        description: _description.text.trim(),
      ),
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MediaCollectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bug Description')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _issue,
              decoration: const InputDecoration(labelText: 'Issue title'),
              validator: requiredField,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Describe the bug',
                alignLabelWithHint: true,
              ),
              validator: requiredField,
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _next, child: const Text('Next')),
          ],
        ),
      ),
    );
  }
}
