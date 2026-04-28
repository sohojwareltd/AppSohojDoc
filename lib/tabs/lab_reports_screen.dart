import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/auth_repository.dart';
import '../api/medicare_api.dart';
import '../api/prescription_mapper.dart';
import '../app_colors.dart';
import '../core/env.dart';

bool _isImageMime(String? mime) {
  if (mime == null || mime.isEmpty) return false;
  final m = mime.toLowerCase();
  return m.contains('jpeg') || m.contains('jpg') || m.contains('png') || m.contains('webp');
}

bool _isPdfMime(String? mime, String? url) {
  if (mime != null && mime.toLowerCase().contains('pdf')) return true;
  final u = url?.toLowerCase() ?? '';
  return u.contains('.pdf');
}

String _labelFromApiDate(String? raw) {
  if (raw == null || raw.isEmpty) return '—';
  final d = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  if (d == null) return raw;
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final min = d.minute.toString().padLeft(2, '0');
  return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year} · $h12:$min $ap';
}

String _suggestedLabelFromPrescription(Map<String, dynamic> p) {
  final created = p['created_at']?.toString();
  return 'Suggested ${_labelFromApiDate(created)}';
}

String _titleFromTests(String testsPlain) {
  final t = testsPlain.trim();
  if (t.isEmpty) return 'Lab tests';
  final parts = t.split(RegExp(r'[\r\n,]+')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  final firstLine = parts.isEmpty ? t : parts.first;
  if (firstLine.length <= 56) return firstLine;
  return '${firstLine.substring(0, 53)}…';
}

/// One file the patient uploaded for a suggested test (newest first in [DoctorLabOrder.uploads]).
class LabReportUpload {
  LabReportUpload({
    required this.id,
    required this.uploadedAtLabel,
    this.imageBytes,
    this.fileUrl,
    this.mimeType,
    this.note,
  });

  final String id;
  final String uploadedAtLabel;
  final Uint8List? imageBytes;
  /// Resolved absolute URL when from API.
  final String? fileUrl;
  final String? mimeType;
  final String? note;

  bool get hasLocalImage => imageBytes != null && imageBytes!.isNotEmpty;

  bool get hasRemoteImagePreview =>
      fileUrl != null && fileUrl!.isNotEmpty && _isImageMime(mimeType);

  bool get hasImage => hasLocalImage || hasRemoteImagePreview;

  bool get hasOpenableFile => fileUrl != null && fileUrl!.isNotEmpty;
}

/// Doctor-suggested tests: patient uploads photos/scans; all versions are kept for review.
class DoctorLabOrder {
  DoctorLabOrder({
    required this.id,
    required this.testName,
    required this.suggestedOnLabel,
    this.note,
    this.uploads = const [],
  });

  final String id;
  final String testName;
  final String suggestedOnLabel;
  final String? note;
  final List<LabReportUpload> uploads;

  bool get uploaded => uploads.isNotEmpty;

  LabReportUpload? get latestUpload => uploaded ? uploads.first : null;
}

/// Doctor-suggested tests: patient uploads a scan or photo so the doctor can review.
class LabReportsScreen extends StatefulWidget {
  const LabReportsScreen({super.key});

  @override
  State<LabReportsScreen> createState() => _LabReportsScreenState();
}

class _LabReportsScreenState extends State<LabReportsScreen> {
  final _picker = ImagePicker();
  final _api = MedicareApi();

  List<DoctorLabOrder> _orders = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final body = await _api.prescriptions(page: 1, perPage: 50);
      final rawList = body['prescriptions'] as List<dynamic>? ?? [];
      final withTests = <Map<String, dynamic>>[];
      for (final e in rawList) {
        final m = Map<String, dynamic>.from(e as Map);
        final tests = stripHtml(m['tests']?.toString()).trim();
        if (tests.isEmpty) continue;
        withTests.add(m);
      }
      final ids = withTests.map((m) => (m['id'] as num).toInt()).toList();
      final reportsByRx = await Future.wait(
        ids.map((id) => _api.prescriptionReports(id)),
      );
      final built = <DoctorLabOrder>[];
      for (var i = 0; i < withTests.length; i++) {
        final m = withTests[i];
        final rxId = (m['id'] as num).toInt();
        final tests = stripHtml(m['tests']?.toString()).trim();
        final uploads = <LabReportUpload>[];
        for (final r in reportsByRx[i]) {
          final url = Env.resolveMediaUrl(r['file_url']?.toString());
          uploads.add(
            LabReportUpload(
              id: r['id']?.toString() ?? '',
              uploadedAtLabel: _labelFromApiDate(r['created_at']?.toString()),
              fileUrl: url.isEmpty ? null : url,
              mimeType: r['mime_type']?.toString(),
              note: r['note']?.toString(),
            ),
          );
        }
        built.add(
          DoctorLabOrder(
            id: '$rxId',
            testName: _titleFromTests(tests),
            suggestedOnLabel: _suggestedLabelFromPrescription(m),
            note: tests,
            uploads: uploads,
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _orders = built;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AuthRepository.instance.readableError(e);
        _orders = [];
        _loading = false;
      });
    }
  }

  Future<void> _pickForOrder(String orderId, ImageSource source) async {
    final rxId = int.tryParse(orderId);
    if (rxId == null) return;
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 2000,
        imageQuality: 85,
      );
      if (!mounted || file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      var name = file.name;
      if (name.isEmpty) name = 'report.jpg';
      await _api.uploadPrescriptionReport(rxId, bytes: bytes, filename: name);
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Report uploaded. Older versions stay in your history.'),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, 100),
        ),
      );
    } on MissingPluginException {
      if (mounted) await _showImagePickerSetupDialog(context);
    } on PlatformException catch (e) {
      if (e.code == 'channel-error' && mounted) {
        await _showImagePickerSetupDialog(context);
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open camera or gallery: ${e.message ?? e.code}'),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthRepository.instance.readableError(e)),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        ),
      );
    }
  }

  /// Shown when `image_picker` native code is not linked (hot reload, stale install, or iOS pods).
  Future<void> _showImagePickerSetupDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Camera & photos need a full rebuild'),
        content: SingleChildScrollView(
          child: Text(
            'The image_picker plugin adds native code. Hot reload or hot restart is not enough — the app must be rebuilt and reinstalled.\n\n'
            '${defaultTargetPlatform == TargetPlatform.iOS ? 'iOS:\n1) Stop the app.\n2) Run: cd ios && pod install && cd ..\n3) Delete the app from the simulator/device.\n4) Run: flutter run\n\n' : ''}'
            '${defaultTargetPlatform == TargetPlatform.android ? 'Android:\n1) Stop the app.\n2) Uninstall Sohojdoctor from the emulator/device.\n3) Run: flutter clean && flutter pub get && flutter run\n\n' : ''}'
            'All platforms:\n• flutter clean && flutter pub get\n• Then run from the terminal or IDE with a full run (not only hot restart).\n\n'
            'This project\'s iOS Podfile uses static frameworks so plugins register reliably after pod install.',
            style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  void _openUploadSheet(String orderId) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Text(
                  'Add lab report',
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'New uploads are added on top. Older versions stay in history so you can compare them anytime.',
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: AppColors.muted,
                        height: 1.45,
                        fontSize: 13,
                      ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.teal.withValues(alpha: 0.12),
                    child: Icon(Icons.photo_camera_outlined, color: AppColors.teal),
                  ),
                  title: const Text('Take photo', style: TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: const Text('Camera — best for a fresh paper report'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickForOrder(orderId, ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.lightTealSurface,
                    child: Icon(Icons.photo_library_outlined, color: AppColors.teal),
                  ),
                  title: const Text('Choose from gallery', style: TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: const Text('Pick an existing photo or scan'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickForOrder(orderId, ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openUploadHistory(String orderId) {
    final order = _orders.firstWhere((e) => e.id == orderId);
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => LabUploadHistoryScreen(order: order),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final pending = _orders.where((o) => !o.uploaded).toList();
    final done = _orders.where((o) => o.uploaded).toList();

    return ColoredBox(
      color: const Color(0xFFF8FAFB),
      child: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, top + 16, 20, 6),
              child: Row(
                children: [
                  if (Navigator.of(context).canPop())
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: AppColors.navy.withValues(alpha: 0.9),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      'Lab reports',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w900,
                            fontSize: 24,
                            letterSpacing: -0.4,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_loading && _orders.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 48, 20, 48),
                child: Center(child: CircularProgressIndicator(color: AppColors.teal)),
              ),
            ),
          if (_error != null && !_loading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _error!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.coral,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _load,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lightTealSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.lightTeal),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.teal.withValues(alpha: 0.9), size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Suggested tests appear here. After you get results, upload a clear photo or scan. Each new upload is saved — open “View uploads” to see the latest and older reports.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.navy.withValues(alpha: 0.85),
                              height: 1.45,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (pending.isNotEmpty) ...[
            SliverToBoxAdapter(child: _SectionTitle(text: 'Waiting for your upload', count: pending.length)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              sliver: SliverList.separated(
                itemCount: pending.length,
                separatorBuilder: (context, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final o = pending[index];
                  return _PendingOrderCard(
                    order: o,
                    onUpload: () => _openUploadSheet(o.id),
                  );
                },
              ),
            ),
          ],
          if (done.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: pending.isNotEmpty ? 14 : 0),
                child: _SectionTitle(text: 'Your uploads on file', count: done.length),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
              sliver: SliverList.separated(
                itemCount: done.length,
                separatorBuilder: (context, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final o = done[index];
                  return _UploadedOrderCard(
                    order: o,
                    onViewUploads: () => _openUploadHistory(o.id),
                    onAddVersion: () => _openUploadSheet(o.id),
                  );
                },
              ),
            ),
          ] else if (!_loading && pending.isEmpty && _error == null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                child: Text(
                  'No lab suggestions right now.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
              ),
            ),
          if (pending.isNotEmpty && done.isEmpty)
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text, required this.count});

  final String text;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      child: Row(
        children: [
          Text(
            text,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  letterSpacing: -0.2,
                ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.teal,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingOrderCard extends StatelessWidget {
  const _PendingOrderCard({required this.order, required this.onUpload});

  final DoctorLabOrder order;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightTealSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.lightTeal),
                ),
                child: Icon(Icons.science_outlined, color: AppColors.teal, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.testName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            height: 1.2,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.suggestedOnLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.navy.withValues(alpha: 0.5),
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.coral.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Action needed',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.coral,
                        fontWeight: FontWeight.w900,
                        fontSize: 10.5,
                      ),
                ),
              ),
            ],
          ),
          if (order.note != null && order.note!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              order.note!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.muted,
                    height: 1.45,
                    fontSize: 13,
                  ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: onUpload,
              icon: const Icon(Icons.document_scanner_outlined, size: 20),
              label: const Text('Upload report'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                elevation: 0,
                textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadedOrderCard extends StatelessWidget {
  const _UploadedOrderCard({
    required this.order,
    required this.onViewUploads,
    required this.onAddVersion,
  });

  final DoctorLabOrder order;
  final VoidCallback onViewUploads;
  final VoidCallback onAddVersion;

  @override
  Widget build(BuildContext context) {
    final latest = order.latestUpload;
    final bytes = latest?.imageBytes;
    final remote = latest?.fileUrl;
    final n = order.uploads.length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: latest != null && latest.hasLocalImage
                      ? Image.memory(bytes!, fit: BoxFit.cover)
                      : latest != null && latest.hasRemoteImagePreview && remote != null
                          ? Image.network(remote, fit: BoxFit.cover)
                          : ColoredBox(
                              color: AppColors.lightTealSurface,
                              child: Icon(Icons.description_outlined, color: AppColors.teal.withValues(alpha: 0.7), size: 32),
                            ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.testName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.history_rounded, size: 16, color: AppColors.teal.withValues(alpha: 0.9)),
                        const SizedBox(width: 6),
                        Text(
                          '$n upload${n == 1 ? '' : 's'} on file',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.teal,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                        ),
                      ],
                    ),
                    if (latest != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Latest: ${latest.uploadedAtLabel}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onViewUploads,
                  icon: Icon(Icons.collections_bookmark_outlined, size: 18, color: AppColors.navy.withValues(alpha: 0.85)),
                  label: Text(
                    'View uploads',
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: AppColors.divider.withValues(alpha: 0.95)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onAddVersion,
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: const Text('Add version'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// All uploads for one test — each row is a tappable card; tap opens full preview.
class LabUploadHistoryScreen extends StatelessWidget {
  const LabUploadHistoryScreen({super.key, required this.order});

  final DoctorLabOrder order;

  void _openPreview(BuildContext context, LabReportUpload upload, {required bool isLatest}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => LabReportPreviewScreen(
          upload: upload,
          testName: order.testName,
          isLatest: isLatest,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uploads = order.uploads;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.navy.withValues(alpha: 0.9)),
        ),
        title: Text(
          order.testName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
              ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Text(
                '${uploads.length} upload${uploads.length == 1 ? '' : 's'} · Newest first. Tap a card to preview.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                      height: 1.45,
                      fontSize: 13,
                    ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottom),
            sliver: SliverList.separated(
              itemCount: uploads.length,
              separatorBuilder: (context, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final u = uploads[index];
                final isLatest = index == 0;
                return _UploadHistoryCard(
                  upload: u,
                  isLatest: isLatest,
                  onTap: () => _openPreview(context, u, isLatest: isLatest),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadHistoryCard extends StatelessWidget {
  const _UploadHistoryCard({
    required this.upload,
    required this.isLatest,
    required this.onTap,
  });

  final LabReportUpload upload;
  final bool isLatest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.88)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 6),
                spreadRadius: -2,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: upload.hasLocalImage
                        ? Image.memory(upload.imageBytes!, fit: BoxFit.cover)
                        : upload.hasRemoteImagePreview && upload.fileUrl != null
                            ? Image.network(upload.fileUrl!, fit: BoxFit.cover)
                            : ColoredBox(
                                color: AppColors.lightTealSurface,
                                child: Icon(
                                  Icons.insert_drive_file_outlined,
                                  color: AppColors.teal.withValues(alpha: 0.65),
                                  size: 34,
                                ),
                              ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              isLatest ? 'Latest upload' : 'Earlier upload',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: AppColors.navy,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    letterSpacing: -0.2,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isLatest ? AppColors.teal.withValues(alpha: 0.12) : AppColors.divider.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isLatest ? 'Current' : 'History',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: isLatest ? AppColors.teal : AppColors.muted,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 10,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        upload.uploadedAtLabel,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.muted,
                              fontSize: 13,
                              height: 1.35,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        upload.hasImage
                            ? 'Tap to open full preview · pinch to zoom'
                            : upload.hasOpenableFile
                                ? 'Tap to preview or open this file'
                                : 'Tap for details',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.teal.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: AppColors.muted.withValues(alpha: 0.5), size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _previewBody(BuildContext context, LabReportUpload upload) {
  if (upload.hasLocalImage) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return InteractiveViewer(
          minScale: 0.5,
          maxScale: 5,
          boundaryMargin: const EdgeInsets.all(48),
          child: SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: Center(
              child: Image.memory(
                upload.imageBytes!,
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
    );
  }
  if (upload.hasRemoteImagePreview && upload.fileUrl != null) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return InteractiveViewer(
          minScale: 0.5,
          maxScale: 5,
          boundaryMargin: const EdgeInsets.all(48),
          child: SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: Center(
              child: Image.network(
                upload.fileUrl!,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator(color: AppColors.teal));
                },
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Icon(Icons.broken_image_outlined, size: 48, color: AppColors.muted),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  if (upload.hasOpenableFile && upload.fileUrl != null && _isPdfMime(upload.mimeType, upload.fileUrl)) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.picture_as_pdf_outlined, size: 64, color: AppColors.teal.withValues(alpha: 0.85)),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () async {
                final uri = Uri.parse(upload.fileUrl!);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.open_in_new_rounded, size: 20),
              label: const Text('Open PDF'),
            ),
          ],
        ),
      ),
    );
  }
  if (upload.hasOpenableFile && upload.fileUrl != null) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: FilledButton.icon(
          onPressed: () async {
            final uri = Uri.parse(upload.fileUrl!);
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
          icon: const Icon(Icons.open_in_new_rounded, size: 20),
          label: const Text('Open file'),
        ),
      ),
    );
  }
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_outlined, size: 52, color: AppColors.muted.withValues(alpha: 0.45)),
          const SizedBox(height: 16),
          Text(
            'No preview available',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            'This upload is stored in your account.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                  height: 1.5,
                ),
          ),
        ],
      ),
    ),
  );
}

/// Full-screen preview for one [LabReportUpload].
class LabReportPreviewScreen extends StatelessWidget {
  const LabReportPreviewScreen({
    super.key,
    required this.upload,
    required this.testName,
    required this.isLatest,
  });

  final LabReportUpload upload;
  final String testName;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.close_rounded, color: AppColors.navy.withValues(alpha: 0.85), size: 26),
        ),
        title: Text(
          'Preview',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
              ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(
              testName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    height: 1.25,
                  ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isLatest ? AppColors.teal.withValues(alpha: 0.1) : AppColors.lightTealSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.lightTeal),
                  ),
                  child: Text(
                    isLatest ? 'Latest version' : 'Earlier version',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.teal,
                          fontWeight: FontWeight.w800,
                          fontSize: 10.5,
                        ),
                  ),
                ),
                Text(
                  upload.uploadedAtLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.navy.withValues(alpha: 0.55),
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F8),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.divider.withValues(alpha: 0.75)),
              ),
              clipBehavior: Clip.antiAlias,
              child: _previewBody(context, upload),
            ),
          ),
          if (upload.hasLocalImage || upload.hasRemoteImagePreview)
            Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 14 + bottom),
              child: Text(
                'Pinch with two fingers to zoom. This is the same file stored in your account.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
              ),
            )
          else if (upload.hasOpenableFile && _isPdfMime(upload.mimeType, upload.fileUrl))
            Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 14 + bottom),
              child: Text(
                'PDFs open in your browser or viewer. You can return here anytime.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
              ),
            )
          else
            SizedBox(height: 8 + bottom),
        ],
      ),
    );
  }
}
