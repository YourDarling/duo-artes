import 'package:flutter/material.dart';
import 'content.dart';
import 'atlas.dart';
part 'reader.dart';
part 'plates.dart';
part 'gallery.dart';
part 'ideas.dart';

const paper = Color(0xfff6ecd4),
    ink = Color(0xff261e17),
    red = Color(0xff812c22);
void main() => runApp(MaterialApp(
    title: 'Две школы меча',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
        fontFamily: 'Lora',
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(seedColor: red)),
    home: const Book(0)));

class Book extends StatefulWidget {
  final int page;
  const Book(this.page, {super.key});
  @override
  State<Book> createState() => _Book();
}

class _Book extends State<Book> with Reader, Library {
  final choices = <int>[];
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void go(int n) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => Book(n)));
  void change(VoidCallback f) {
    scroll.jumpTo(0);
    setState(f);
  }

  Widget words(String s, double size,
          {bool italic = false,
          bool left = false,
          Color color = ink,
          double space = 0}) =>
      Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(s,
              textAlign: left ? TextAlign.start : TextAlign.center,
              style: TextStyle(
                  fontSize: size,
                  height: 1.28,
                  color: color,
                  letterSpacing: space,
                  fontStyle: italic ? FontStyle.italic : FontStyle.normal)));
  Widget rub(String s) => words(s.toUpperCase(), 13, color: red, space: 1.7);
  Widget rule() => Row(children: [
        for (int j = 0; j < 2; j++) ...[
          const Expanded(child: Divider(color: ink, thickness: .7)),
          if (j == 0)
            const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.diamond_outlined, size: 16, color: red))
        ]
      ]);
  Widget art(int i) => AspectRatio(
      aspectRatio: 1.5,
      child: ColorFiltered(
          colorFilter: const ColorFilter.mode(paper, BlendMode.multiply),
          child: Image.asset('assets/$i.png',
              excludeFromSemantics: true, fit: BoxFit.contain)));
  Widget btn(String name, VoidCallback f, [bool fill = false]) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Material(
          color: fill ? red : Colors.transparent,
          shape: Border.all(color: fill ? red : ink, width: .8),
          child: InkWell(
              onTap: f,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 51),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      child: Row(children: [
                        Expanded(
                            child: words(name, 18, color: fill ? paper : ink)),
                        Icon(Icons.chevron_right,
                            size: 19, color: fill ? paper : red)
                      ]))))));
  Widget link(int i) => btn('${roman[i - 1]}   ·   ${schools[i]}', () => go(i));
  List<Widget> chapter(int i) => [
        rub('Глава ${roman[i - 1]}   ·   ${i == 1 ? "Немецкие земли" : "Италия"}'),
        words(i == 1 ? 'Искусство инициативы' : 'Мера и время', 31),
        art(i),
        words(i == 1 ? 'Kunst des Fechtens' : 'Arte dell’armizare', 17,
            italic: true, color: red),
        words(intro[i], 19, italic: true),
        btn('Стойки, приёмы и принципы', () => go(5 + i), true),
        rule(),
        for (final t in terms[i]) ...[
          words(t.split('|').first, 22, color: red),
          words(t.split('|').last, 18, left: true)
        ],
        rule(),
        words('Десять заповедей', 27),
        words('Вольное наставление от лица мастера', 15, italic: true),
        for (int n = 0; n < 10; n++)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
                width: 40, child: words(roman[n], 17, left: true, color: red)),
            Expanded(child: words(laws[i][n], 18, left: true))
          ]),
        rule(),
        btn('К оглавлению', () => Navigator.popUntil(context, (r) => r.isFirst))
      ];
  List<Widget> trial() {
    final n = choices.length;
    if (n < quiz.length) {
      final q = quiz[n];
      return [
        rub('Вопрос ${n + 1} из ${quiz.length}'),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (int k = 0; k < quiz.length; k++)
            Icon(k < n ? Icons.diamond : Icons.diamond_outlined,
                size: 20, color: k <= n ? red : Colors.brown.shade200)
        ]),
        words(q[0], 26),
        art(0),
        for (final a in (n.isEven ? [1, 2] : [2, 1]))
          btn(q[a], () => change(() => choices.add(a))),
        btn('Оба близки', () => change(() => choices.add(0))),
        if (n > 0)
          TextButton(
              onPressed: () => change(choices.removeLast),
              child: words('Вернуться на шаг', 16, color: red))
      ];
    }
    final d = choices.where((v) => v == 1).length,
        it = choices.where((v) => v == 2).length;
    final winner = d == it
        ? 0
        : d > it
            ? 1
            : 2;
    return [
      rub('Итог испытания'),
      words(
          [
            'Тебе близки обе школы',
            'Начни с Лихтенауэра',
            'Начни с Фиоре'
          ][winner],
          28),
      art(winner),
      words('Немецкая — $d   ·   Итальянская — $it\nОбе — ${n - d - it}', 17,
          color: red),
      for (final i in [1, 2])
        if (choices.contains(i))
          words(
              '${schools[i]}. Тебя привлекли такие темы, как ${[
                for (int k = 0; k < n; k++)
                  if (choices[k] == i) quiz[k][i + 2]
              ].join(", ")}.',
              17,
              left: true),
      words(
          [
            'Прочти оба наставления и выбери по одной заповеди, которую захочется запомнить.',
            'Открой немецкую главу и прочти о смене ролей. Затем сравни Indes с итальянским Tempo.',
            'Начни с четырёх даров Фиоре. Какой из них ты узнаёшь в наставлениях немецкого мастера?'
          ][winner],
          18,
          italic: true),
      words(
          'Каждый отдельный выбор даёт один голос. Общие ответы не меняют перевес. Это подсказка для чтения, а не оценка способностей.',
          15),
      for (final i in winner == 2 ? [2, 1] : [1, 2]) link(i),
      btn('Пройти заново', () => change(choices.clear))
    ];
  }

  List<Widget> pages(int p) {
    if (p == 1 || p == 2) return chapter(p);
    if (p >= 100) return ideaPage(p - 100);
    if (p == 99)
      return [
        words('Указатель источников', 26),
        words(
            'Удерживай адрес, чтобы скопировать ссылку. Для чтения внешних текстов нужен интернет.',
            16),
        ...sourceNotes(List.generate(sources.length, (i) => i))
      ];
    if (p == 9) return library();
    if (p >= 10) return article(entries[p - 10]);
    if (p == 8) return parallels();
    if (p >= 5) return index(p);
    if (p == 3) return trial();
    if (p == 4)
      return [
        rub('Послесловие'),
        words('О книгах и мастерах', 28),
        btn('Указатель источников', () => go(99)),
        words(
            'В этих главах собраны разные голоса XIV–XVII веков. Обе традиции ценили и рассудительность, и решимость. Статьи о стойках и приёмах сопоставляют длинный меч Рингека и меч в двух руках у Фиоре. Рапира Капоферро рассматривается отдельно.',
            18,
            left: true),
        words(
            'Заповеди и гравюры созданы для этого издания. Опрос отражает интерес к темам книги.',
            18,
            left: true),
        rule(),
        for (final s in [
          'Рингек · Mscr.Dresd.C.487|Глосса к стихам Лихтенауэра. Четыре стойки, особые удары и работа в соединении.',
          'Иоахим Мейер · 1570|Первая книга. Три части поединка на длинном мече.',
          'Аугсбург · ок. 1568|Городской порядок для мастеров меча и вольных фехтовальщиков.',
          'MS 3227a · Лихтенауэр|Вводные стихи и толкования к искусству длинного меча.',
          'Фиоре деи Либери · Fior di battaglia|Рукопись Getty, MS Ludwig XV 13, лист 32r. Четыре зверя и семь направлений меча.',
          'Акилле Мароццо · Opera nova|Главы 3–8. Новички, наставники и обычаи школы.',
          'Ридольфо Капоферро · Gran simulacro|1610 год. Главы о мере и времени.'
        ]) ...[
          words(s.split('|')[0], 20, color: red),
          words(s.split('|')[1], 17)
        ],
        rule(),
        words('Первое занятие', 24),
        words(
            'Выбери клуб исторического фехтования, где новичкам объясняют правила остановки и проверяют защиту. Спроси, какой трактат читают в группе и как проходит вводный урок.',
            18,
            left: true)
      ];
    return [
      rub('Трактат о фехтовании'),
      words('Две школы меча', 34),
      words('Немецкие земли и Италия\nXIV — XVII вв.', 17, italic: true),
      art(0),
      rule(),
      btn('База знаний · 16 наставлений', () => go(9), true),
      btn('Энциклопедия школ', () => go(5)),
      btn('Один эпизод, два взгляда', () => go(8)),
      btn('Узнать за шесть вопросов', () => go(3)),
      const SizedBox(height: 8),
      link(1),
      link(2),
      TextButton(
          onPressed: () => go(4),
          child: words('Об издании и источниках', 16, color: red))
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.page;
    return Scaffold(
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: Container(
                        margin: const EdgeInsets.all(9),
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                            border: Border.all(color: ink, width: 1.5)),
                        child: Container(
                            decoration: BoxDecoration(
                                border: Border.all(color: ink, width: .6),
                                gradient: const LinearGradient(colors: [
                                  Color(0xffeedfbe),
                                  paper,
                                  paper,
                                  Color(0xffeedfbe)
                                ], stops: [
                                  0,
                                  .12,
                                  .88,
                                  1
                                ])),
                            child: Column(children: [
                              if (p > 0)
                                Row(children: [
                                  IconButton(
                                      tooltip: 'Назад',
                                      onPressed: () => Navigator.pop(context),
                                      icon: const Icon(Icons.arrow_back,
                                          color: red)),
                                  Expanded(child: rub('Две школы меча')),
                                  IconButton(
                                      tooltip: 'Оглавление',
                                      onPressed: () => Navigator.popUntil(
                                          context, (r) => r.isFirst),
                                      icon: const Icon(Icons.menu_book,
                                          color: red))
                                ]),
                              Expanded(
                                  child: SingleChildScrollView(
                                      controller: scroll,
                                      padding: EdgeInsets.fromLTRB(
                                          17, p == 0 ? 18 : 4, 17, 18),
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            rule(),
                                            ...pages(p),
                                            rule()
                                          ])))
                            ])))))));
  }
}
