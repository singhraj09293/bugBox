import 'dart:io';
import 'package:bug_box/featues/feedback/presentation/thank_you_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'bloc/feedback_bloc.dart';
import 'bloc/feedback_event.dart';
import 'bloc/feedback_state.dart';

class MediaCollectionScreen extends StatelessWidget {
  const MediaCollectionScreen({super.key});

  Future<void> _pickImages(BuildContext context) async {
    final files = await ImagePicker().pickMultiImage();
    if (!context.mounted) return;
    for (final f in files) {
      context.read<FeedbackBloc>().add(MediaAdded(uri: f.path, type: 'image'));
    }
  }

  Future<void> _pickVideo(BuildContext context) async {
    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file == null || !context.mounted) return;
    context.read<FeedbackBloc>().add(MediaAdded(uri: file.path, type: 'video'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attach Media')),
      body: BlocConsumer<FeedbackBloc, FeedbackState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          if (state.status == FeedbackStatus.success) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ThankYouScreen()),
            );
          } else if (state.status == FeedbackStatus.failure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error ?? 'Error')));
          }
        },
        builder: (context, state) {
          final saving = state.status == FeedbackStatus.saving;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _pickImages(context),
                      icon: const Icon(Icons.image),
                      label: const Text('Add images'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () => _pickVideo(context),
                      icon: const Icon(Icons.videocam),
                      label: const Text('Add video'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: state.media.isEmpty
                      ? const Center(child: Text('No media added (optional)'))
                      : GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                              ),
                          itemCount: state.media.length,
                          itemBuilder: (context, i) {
                            final item = state.media[i];
                            return Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: item.type == 'image'
                                      ? Image.file(
                                          File(item.uri),
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          color: Colors.black12,
                                          child: const Icon(
                                            Icons.play_circle,
                                            size: 40,
                                          ),
                                        ),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: IconButton(
                                    icon: const Icon(Icons.cancel),
                                    onPressed: () => context
                                        .read<FeedbackBloc>()
                                        .add(MediaRemoved(i)),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saving
                        ? null
                        : () => context.read<FeedbackBloc>().add(
                            FeedbackSubmitted(),
                          ),
                    child: saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Submit'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
