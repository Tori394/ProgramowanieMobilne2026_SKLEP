import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'szczegoly.dart';
import 'produkt.dart';
import 'dart:convert';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
      ),
      home: const Sklep(),
    );
  }
}

class Sklep extends StatefulWidget {
  const Sklep({super.key});

  @override
  State<Sklep> createState() => _SklepState();
}

class _SklepState extends State<Sklep> {
  final ScrollController kontroler = ScrollController();

  bool przewinieto = false;
  bool ladowanie = true;

  String? blad;

  int towaryWKoszyku = 0;
  int wybranaZakladka = 0;

  List<Produkt> produkty = [];

  final Set<int> ulubione = {};

  @override
  void initState() {
    super.initState();

    wczytajProdukty();

    kontroler.addListener(() {
      final bool nowaWartosc = kontroler.offset > 0;

      if (nowaWartosc != przewinieto) {
        setState(() {
          przewinieto = nowaWartosc;
        });
      }
    });
  }

  @override
  void dispose() {
    kontroler.dispose();
    super.dispose();
  }

  Future<void> wczytajProdukty() async {
    try {
      final String jsonString =
          await rootBundle.loadString('assets/data/produkty.json');

      final List<dynamic> dane = jsonDecode(jsonString);

      final List<Produkt> lista = dane.map((element) {
        return Produkt.fromJson(
          element as Map<String, dynamic>,
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        produkty = lista;
        ladowanie = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        blad = e.toString();
        ladowanie = false;
      });
    }
  }

  void przelaczUlubione(int index) {
    setState(() {
      if (ulubione.contains(index)) {
        ulubione.remove(index);
      } else {
        ulubione.add(index);
      }
    });
  }

  Future<void> otworzProdukt(int i) async {
    final Produkt produkt = produkty[i];

    final wynik = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Szczegoly(
          nazwa: produkt.nazwa,
          ocena: produkt.ocena,
          cena: produkt.cena,
          opis: produkt.opis,
          obrazek: produkt.obrazek,
        ),
      ),
    );

    if (!mounted) return;

    if (wynik == true) {
      setState(() {
        towaryWKoszyku++;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Dodano produkt do koszyka! ${produkt.nazwa}',
          ),
        ),
      );
    }
  }

  Widget sklepBody() {
    return CustomScrollView(
      controller: kontroler,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: Text(
                'Polecane ${produkty.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: SizedBox(
            height: 160,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: produkty.length < 5
                  ? produkty.length
                  : 5,
              separatorBuilder: (context, i) =>
                  const SizedBox(width: 12),
              itemBuilder: (context, i) {
                return GestureDetector(
                  onTap: () => otworzProdukt(i),
                  child: Container(
                    width: 240,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 2,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        produkty[i].obrazek,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;

                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.broken_image);
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(
                'Produkty ${produkty.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),
          ),
        ),

        SliverList.builder(
          itemCount: produkty.length,
          itemBuilder: (context, i) {
            final produkt = produkty[i];

            return Card(
              child: ListTile(
                leading: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      produkt.obrazek,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;

                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.broken_image);
                      },
                    ),
                  ),
                ),
                title: Text(
                  produkt.nazwa,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${produkt.cena} zł • ocena: '
                  '${produkt.ocena.toStringAsFixed(1)}',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => otworzProdukt(i),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget galeriaBody() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: produkty.length,
      itemBuilder: (context, i) {
        final bool polubione = ulubione.contains(i);

        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                produkty[i].obrazek,
                fit: BoxFit.cover,
              ),
              Positioned(
                bottom: 6,
                right: 6,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => przelaczUlubione(i),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        polubione
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: polubione
                            ? Colors.red
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget informacjeBody() {
    final double srednia = produkty.isEmpty
        ? 0
        : produkty.map((p) => p.ocena).reduce((a, b) => a + b) /
            produkty.length;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'To jest przykładowa aplikacja',
            style: TextStyle(fontSize: 22),
          ),
          const SizedBox(height: 20),
          Text(
            'Produkty: ${produkty.length}',
            style: const TextStyle(fontSize: 16),
          ),
          Text(
            'Ulubione: ${ulubione.length}',
            style: const TextStyle(fontSize: 16),
          ),
          Text(
            'W koszyku: $towaryWKoszyku',
            style: const TextStyle(fontSize: 16),
          ),
          Text(
            'Średnia ocen: ${srednia.toStringAsFixed(1)}',
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          wybranaZakladka == 0
              ? (przewinieto ? 'Przewinięto' : 'Sklep')
              : wybranaZakladka == 1
                  ? 'Galeria: ulubione ${ulubione.length}'
                  : 'Info',
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.shopping_cart, size: 28),
              Positioned(
                right: 1,
                top: -8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$towaryWKoszyku',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),


      body: ladowanie
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : blad != null
              ? Center(
                  child: Text('Błąd wczytywania'),
                )
              : produkty.isEmpty
                  ? const Center(
                      child: Text('Nie udało się wczytać produktów'),
                    )
                  : IndexedStack(
                      index: wybranaZakladka,
                      children: [
                        sklepBody(),
                        galeriaBody(),
                        informacjeBody(),
                      ],
                    ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: wybranaZakladka,
        onTap: (index) {
          setState(() {
            wybranaZakladka = index;
          });
        },
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: 'Sklep',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.image),
            label: 'Galeria',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info),
            label: 'Info',
          ),
        ],
      ),
    );
  }
}
