part of 'main.dart';

class Gallery extends StatefulWidget {
  final Entry entry;
  const Gallery(this.entry, {super.key});
  @override
  State<Gallery> createState() => _Gallery();
}

class _Gallery extends State<Gallery> {
  int frame = 0;
  void enlarge() => showDialog<void>(
      context: context,
      useSafeArea: true,
      builder: (_) => StatefulBuilder(builder: (context, update) {
            final e = widget.entry, poses = plates[e.name]!;
            return Dialog.fullscreen(
                backgroundColor: paper,
                child: SafeArea(
                    child: Column(children: [
                  Row(children: [
                    const CloseButton(),
                    Expanded(
                        child: Text(
                            '${e.name}   ·   ${frame + 1} / ${poses.length}',
                            style: const TextStyle(fontSize: 18)))
                  ]),
                  Expanded(
                      child: InteractiveViewer(
                          key: ValueKey(frame),
                          maxScale: 5,
                          child: Center(child: Plate(e, frame)))),
                  Flexible(
                      flex: 0,
                      child: Row(children: [
                        IconButton(
                            tooltip: 'Предыдущий кадр',
                            onPressed: frame == 0
                                ? null
                                : () => update(() => setState(() => frame--)),
                            icon: const Icon(Icons.chevron_left)),
                        Expanded(
                            child: Text(poses[frame].note,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 16))),
                        IconButton(
                            tooltip: 'Следующий кадр',
                            onPressed: frame == poses.length - 1
                                ? null
                                : () => update(() => setState(() => frame++)),
                            icon: const Icon(Icons.chevron_right))
                      ])),
                  const SizedBox(height: 14)
                ])));
          }));
  @override
  Widget build(BuildContext context) {
    final e = widget.entry, poses = plates[e.name]!;
    return Column(children: [
      for (int n = 0; n < poses.length; n++) ...[
        if (poses.length > 1)
          Text('КАДР  ${roman[n]}',
              style: const TextStyle(color: red, letterSpacing: 2)),
        Semantics(
            button: true,
            label: 'Увеличить рисунок ${n + 1}',
            child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  frame = n;
                  enlarge();
                },
                child: Plate(e, n))),
        Text(poses[n].note,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 17,
                fontStyle: FontStyle.italic,
                height: 1.28,
                color: ink)),
        const SizedBox(height: 16)
      ],
      Text(
          poses.length == 1
              ? 'Нажми на гравюру, чтобы рассмотреть стойку крупнее.'
              : 'Мастер слева, партнёр справа. Нажми на любой из трёх кадров, чтобы увеличить его и листать серию стрелками.',
          style: const TextStyle(color: ink, fontSize: 15)),
      const SizedBox(height: 8),
      const Text(
          'Современная художественная реконструкция. Положение кистей и расстояния переданы условно.',
          style:
              TextStyle(color: ink, fontStyle: FontStyle.italic, fontSize: 14)),
      const Divider(color: ink)
    ]);
  }
}
