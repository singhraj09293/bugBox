import 'package:bug_box/core/utilities/validator.dart';
import 'package:bug_box/featues/auth/presentation/bloc/auth_bloc.dart';
import 'package:bug_box/featues/auth/presentation/bloc/auth_event.dart';
import 'package:bug_box/featues/export/presentation/bloc/export_bloc.dart';
import 'package:bug_box/featues/export/presentation/bloc/export_event.dart';
import 'package:bug_box/featues/export/presentation/bloc/export_state.dart';
import 'package:bug_box/featues/feedback/presentation/bloc/feedback_bloc.dart';
import 'package:bug_box/featues/feedback/presentation/bloc/feedback_event.dart';
import 'package:bug_box/featues/feedback/presentation/bug_description_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});
  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _contact = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    context.read<FeedbackBloc>().add(
      DetailsSubmitted(
        name: _name.text.trim(),
        email: _email.text.trim(),
        contact: _contact.text.trim(),
      ),
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BugDescriptionScreen()),
    ).then((_) {
      _name.clear();
      _email.clear();
      _contact.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ExportBloc, ExportState>(
      listenWhen: (p, c) =>
          p.status != c.status &&
          c.status != ExportStatus.working &&
          c.status != ExportStatus.idle,
      listener: (context, state) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message ?? ''))),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('User Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Export CSV',
              onPressed: () =>
                  context.read<ExportBloc>().add(ExportRequested()),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => context.read<AuthBloc>().add(SignOutRequested()),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: requiredField,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: emailValidator,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contact,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Contact number'),
                validator: phoneValidator,
              ),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _next, child: const Text('Next')),
            ],
          ),
        ),
      ),
    );
  }
}
