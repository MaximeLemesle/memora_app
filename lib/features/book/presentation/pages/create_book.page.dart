import 'package:flutter/material.dart';
import 'package:memora_app/core/services/analytics.service.dart';
import 'package:memora_app/core/widgets/button.widget.dart';
import 'package:memora_app/features/book/data/book.service.dart';
import 'package:memora_app/features/book/data/photo_import.service.dart';
import 'package:memora_app/l10n/app_localizations.dart';

/// The v2 entry point: a title, a pile of photos, one button.
class CreateBookPage extends StatefulWidget {
  const CreateBookPage({super.key});

  static const int minPhotos = 12;

  @override
  State<CreateBookPage> createState() => _CreateBookPageState();
}

class _CreateBookPageState extends State<CreateBookPage> {
  final _title = TextEditingController();
  final _service = BookService();
  final List<PickedPhoto> _photos = [];
  bool _busy = false;
  String? _progress;

  @override
  void initState() {
    super.initState();
    Analytics.bookStarted();
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    setState(() => _busy = true);
    try {
      final picked = await _service.photos.pickPhotos();
      final known = _photos.map((p) => p.file.name).toSet();
      setState(() =>
          _photos.addAll(picked.where((p) => !known.contains(p.file.name))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (_title.text.trim().isEmpty) {
      messenger
          .showSnackBar(SnackBar(content: Text(l10n.createBookTitleMissing)));
      return;
    }
    if (_photos.length < CreateBookPage.minPhotos) {
      messenger.showSnackBar(SnackBar(
          content: Text(l10n.createBookMinPhotos(CreateBookPage.minPhotos))));
      return;
    }
    setState(() => _busy = true);
    try {
      final created = await _service.createBook(
        title: _title.text.trim(),
        picked: _photos,
        onProgress: (done, total) {
          if (!mounted) return;
          setState(() => _progress = done < total
              ? l10n.createBookUploading(done + 1, total)
              : l10n.createBookLayingOut);
        },
      );
      await Analytics.bookCreated(
          photos: _photos.length, pages: created.pageCount);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/book_preview_page',
          arguments: created.album);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric('$e'))));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.createBookTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.createBookIntro, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 24),
              TextField(
                controller: _title,
                enabled: !_busy,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.createBookNameLabel,
                  hintText: l10n.createBookNameHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(l10n.createBookPhotoCount(_photos.length),
                        style: theme.textTheme.titleSmall),
                  ),
                  TextButton.icon(
                    onPressed: _busy ? null : _pick,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(_photos.isEmpty
                        ? l10n.createBookPickPhotos
                        : l10n.createBookAddPhotos),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _photos.isEmpty
                    ? Center(
                        child: Text(
                          l10n.createBookMinPhotos(CreateBookPage.minPhotos),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                        itemCount: _photos.length,
                        itemBuilder: (context, i) => Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(_photos[i].bytes,
                                fit: BoxFit.cover, cacheWidth: 200),
                            if (!_busy)
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _photos.removeAt(i)),
                                  child: const CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.black54,
                                    child: Icon(Icons.close,
                                        size: 12, color: Colors.white),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              if (_progress != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(children: [
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Text(_progress!, style: theme.textTheme.bodySmall),
                  ]),
                ),
              ButtonWidget(
                label: l10n.createBookSubmit,
                variant: ButtonVariant.primary,
                size: ButtonSize.big,
                fullWidth: true,
                onPressed: _busy ? () {} : _create,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
