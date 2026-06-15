import 'package:flutter/material.dart';

import '../data/deterministic_media_source.dart';
import '../data/media_reference_paths.dart';
import '../models/handoff_record.dart';
import '../models/handoff_status.dart';
import '../state/handoff_page_inventory.dart';

class StatusHeader extends StatelessWidget {
  const StatusHeader({
    super.key,
    required this.pageTitle,
    required this.statusMessage,
    required this.recordCount,
    required this.locationLabel,
  });

  final String pageTitle;
  final String statusMessage;
  final int recordCount;
  final String locationLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: const BoxDecoration(
        color: Color(0xFF405B8A),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Tool Room Handoff Log',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            pageTitle,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              HeaderPill(
                  icon: Icons.inventory_2,
                  label: '$recordCount session record(s)'),
              HeaderPill(icon: Icons.location_on, label: locationLabel),
              HeaderPill(icon: Icons.sync, label: statusMessage),
            ],
          ),
        ],
      ),
    );
  }
}

class HeaderPill extends StatelessWidget {
  const HeaderPill({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 230),
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class RouteDock extends StatelessWidget {
  const RouteDock({
    super.key,
    required this.pages,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<HandoffPageSpec> pages;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 12,
      color: Colors.white,
      child: SizedBox(
        height: 78,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          scrollDirection: Axis.horizontal,
          itemBuilder: (context, index) {
            final selected = index == selectedIndex;
            return Semantics(
              button: true,
              selected: selected,
              label: pages[index].title,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 112,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF405B8A)
                        : const Color(0xFFF5F6F9),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: selected
                            ? const Color(0xFF405B8A)
                            : const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(pages[index].icon,
                          color:
                              selected ? Colors.white : const Color(0xFF405B8A),
                          size: 18),
                      const SizedBox(height: 4),
                      Text(
                        pages[index].title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color:
                              selected ? Colors.white : const Color(0xFF1A1A2E),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemCount: pages.length,
        ),
      ),
    );
  }
}

class ScreenScroll extends StatelessWidget {
  const ScreenScroll({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in children) ...[
                  child,
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(subtitle,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: const Color(0xFF6B7280))),
      ],
    );
  }
}

class ScannerPreview extends StatelessWidget {
  const ScannerPreview({
    super.key,
    required this.flashEnabled,
    required this.recordCount,
    required this.mediaRefCount,
  });

  final bool flashEnabled;
  final int recordCount;
  final int mediaRefCount;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.05,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            colors: [Color(0xFF101827), Color(0xFF405B8A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: const [
            BoxShadow(
                color: Color(0x22000000), blurRadius: 18, offset: Offset(0, 8))
          ],
        ),
        child: Stack(
          children: [
            const Center(
              child: Icon(Icons.qr_code_2, size: 144, color: Colors.white24),
            ),
            Center(
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFBF7D47), width: 4),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Center(
                  child: Text('deterministic scanner reticle overlay',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
            Positioned(
              left: 14,
              top: 14,
              child: DarkPill(label: 'session counter pill · $recordCount'),
            ),
            Positioned(
              right: 14,
              top: 14,
              child: DarkPill(label: flashEnabled ? 'flash on' : 'flash off'),
            ),
            Positioned(
              left: 14,
              bottom: 14,
              child: DarkPill(label: '$mediaRefCount persisted media ref(s)'),
            ),
          ],
        ),
      ),
    );
  }
}

class DarkPill extends StatelessWidget {
  const DarkPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          borderRadius: BorderRadius.circular(999)),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class DeterministicMediaImage extends StatelessWidget {
  const DeterministicMediaImage({
    super.key,
    required this.mediaRef,
    this.semanticLabel,
  });

  final String mediaRef;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.memory(
      const DeterministicMediaSource().previewBytes(mediaRef),
      key: Key('media_preview_$mediaRef'),
      semanticLabel: semanticLabel ?? 'persisted deterministic media preview',
      fit: BoxFit.cover,
      gaplessPlayback: true,
    );
  }
}

class MediaPreviewStrip extends StatelessWidget {
  const MediaPreviewStrip({
    super.key,
    required this.title,
    required this.mediaRefs,
    required this.large,
  });

  final String title;
  final List<String> mediaRefs;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: large ? 270 : 150,
      decoration: BoxDecoration(
        color: const Color(0xFFE8EDF5),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFD0DAEA)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Expanded(
            child: mediaRefs.isEmpty
                ? const Center(child: Text('No persisted media refs'))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) => ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        width: large ? 190 : 96,
                        child: DeterministicMediaImage(
                          mediaRef: ToolRoomMediaReferencePaths
                              .normalizeRelativeMediaRef(mediaRefs[index]),
                          semanticLabel: 'persisted media preview ${index + 1}',
                        ),
                      ),
                    ),
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemCount: mediaRefs.length,
                  ),
          ),
          const SizedBox(height: 4),
          Text(
              '${mediaRefs.length} persisted media ref(s) · Image.memory preview',
              key: const Key('attachment_count_readback')),
        ],
      ),
    );
  }
}

class FilterChipButton extends StatelessWidget {
  const FilterChipButton(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class HandoffCardView extends StatelessWidget {
  const HandoffCardView(
      {super.key, required this.record, required this.onOpen});

  final HandoffRecord record;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return PlainCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EDF5),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: DeterministicMediaImage(
                    mediaRef: record.mediaRefs.isEmpty
                        ? DeterministicMediaSource.seedRefs.first
                        : record.mediaRefs.first,
                    semanticLabel: 'board persisted media thumbnail',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.toolName,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Chip(label: Text(record.borrowerName)),
                        Chip(
                            label: Text(
                                'due ${formatDateTime(record.expectedReturnAt)}')),
                        Chip(label: Text('${record.mediaRefs.length} media')),
                        if (record.status == HandoffStatus.needsRevision)
                          const Chip(label: Text('needs-revision')),
                        if (record.revisionReason != null)
                          Chip(
                            label: Text(
                              record.revisionReason!,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.circle, color: record.status.color, size: 14),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(
                      '${record.status.storageKey} · checkout ${formatDateTime(record.checkoutAt)}')),
              TextButton(onPressed: onOpen, child: const Text('Open detail')),
            ],
          ),
        ],
      ),
    );
  }
}

class ReadbackRow {
  const ReadbackRow(this.label, this.value);

  final String label;
  final String value;
}

class ReadbackCard extends StatelessWidget {
  const ReadbackCard({super.key, required this.rows});

  final List<ReadbackRow> rows;

  @override
  Widget build(BuildContext context) {
    return PlainCard(
      child: Column(
        children: rows
            .map(
              (row) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(row.label,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF6B7280))),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(row.value,
                          textAlign: TextAlign.right,
                          key: Key('readback_${row.label}')),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class Timeline extends StatelessWidget {
  const Timeline({super.key, required this.history});

  final List<String> history;

  @override
  Widget build(BuildContext context) {
    return PlainCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('History timeline',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          for (final item in history)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle,
                      size: 16, color: Color(0xFF10B981)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key,
      required this.title,
      required this.actionLabel,
      required this.onPressed});

  final String title;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PlainCard(
      child: Column(
        children: [
          const Icon(Icons.inventory_2_outlined,
              size: 48, color: Color(0xFF405B8A)),
          const SizedBox(height: 10),
          Text(title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          FilledButton(onPressed: onPressed, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class PlainCard extends StatelessWidget {
  const PlainCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFE5E7EB))),
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );
  }
}

String formatDateTime(DateTime value) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(value.month)}/${two(value.day)} ${two(value.hour)}:${two(value.minute)}';
}

String formatDay(DateTime value) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${value.year}-${two(value.month)}-${two(value.day)}';
}
