part of 'main.dart';

mixin Reader on State<Book> {
  Widget words(String s, double size,
      {bool italic = false,
      bool left = false,
      Color color = ink,
      double space = 0});
  Widget rub(String s);
  Widget rule();
  Widget btn(String name, VoidCallback f, [bool fill = false]);
  void go(int n);
  int filter = 0;
  String query = '';
  String fold(String s) => s
      .toLowerCase()
      .replaceAll('ё', 'е')
      .replaceAll('ü', 'u')
      .replaceAll('ß', 'ss');
  void open(Entry e) => go(10 + entries.indexOf(e));
  List<Widget> index(int page) {
    final school = page - 5;
    final kinds = ['Все', 'Стойки', 'Приёмы', 'Принципы'];
    final hit = entries
        .where((e) =>
            (school == 0 || e.school == school) &&
            (filter == 0 || kinds[filter] == e.kind) &&
            fold([e.name, e.title, refs[e.ref], e.description, e.lesson]
                    .join(' '))
                .contains(fold(query.trim())))
        .toList();
    return [
      rub(school == 0 ? 'Обе традиции' : schools[school]),
      words('Энциклопедия', 30),
      words(
          'Выбери статью или найди слово в тексте. Примеры и вопросы составлены для этого издания.',
          16,
          italic: true),
      TextField(
          onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(
              hintText: 'Бык, misura, Фиоре…',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder())),
      const SizedBox(height: 8),
      Wrap(alignment: WrapAlignment.center, spacing: 6, children: [
        for (int j = 0; j < 4; j++)
          ChoiceChip(
              label: Text(kinds[j]),
              selected: j == filter,
              showCheckmark: false,
              selectedColor: red,
              labelStyle: TextStyle(color: j == filter ? paper : ink),
              onSelected: (_) => setState(() => filter = j))
      ]),
      if (hit.isEmpty)
        words('Совпадений нет. Попробуй часть слова или выбери «Все».', 18)
      else ...[
        rub('Статей в подборке · ${hit.length}'),
        for (final i in [1, 2])
          if (hit.any((e) => e.school == i)) ...[
            rule(),
            words(schools[i], 23),
            for (final k in kinds.skip(1))
              if (hit.any((e) => e.school == i && e.kind == k)) ...[
                rub(k),
                for (final e in hit.where((e) => e.school == i && e.kind == k))
                  btn('${e.name}\n${e.title}', () => open(e))
              ]
          ]
      ]
    ];
  }

  List<Widget> article(Entry e) {
    final group =
        entries.where((a) => a.school == e.school && a.kind == e.kind).toList();
    final n = group.indexOf(e);
    return [
      rub(schools[e.school]),
      words(e.name, 29),
      words(e.title, 21, color: red, italic: true),
      rule(),
      rub('${e.kind} · ${n + 1} из ${group.length}'),
      if (plates.containsKey(e.name)) Gallery(e),
      words(e.description, 19, left: true),
      words(refs[e.ref], 15, italic: true, color: red),
      rule(),
      words('Пример', 23, color: red),
      words(e.example, 18, left: true),
      words('Чему учит', 23, color: red),
      words(e.lesson, 19, left: true, italic: true),
      rule(),
      if (n + 1 < group.length)
        btn(
            'Далее · ${group[n + 1].name}',
            () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (_) => Book(10 + entries.indexOf(group[n + 1])))),
            true),
      btn('К списку', () => Navigator.pop(context))
    ];
  }

  List<Widget> parallels() => [
        rub('Сравнительное чтение'),
        words('Один эпизод, два взгляда', 28),
        words(
            'Прочти сцену, предложи своё объяснение и открой обе статьи. После каждой вернись стрелкой к вопросу.',
            17,
            italic: true),
        for (final c in cases) ...[
          rule(),
          words(c.$1, 24, color: red),
          words(c.$2, 19, left: true),
          for (final a in [(1, c.$3, c.$4), (2, c.$5, c.$6)]) ...[
            rub(schools[a.$1]),
            words(a.$3, 18, left: true, italic: true),
            btn(a.$2, () => open(entries.singleWhere((e) => e.name == a.$2)))
          ]
        ]
      ];
}
