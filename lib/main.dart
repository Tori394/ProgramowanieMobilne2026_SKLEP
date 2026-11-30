import 'package:flutter/material.dart';
import 'dane.dart';
import 'szczegoly.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: const Sklep(),
    );
  }
}

const List<Map<String, dynamic>> produkty = [
  {
    'nazwa': 'Zegarek sportowy',
    'cena': 349,
    'obrazek':
        'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Słuchawki bezprzewodowe',
    'cena': 199,
    'obrazek':
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Buty do biegania',
    'cena': 289,
    'obrazek':
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Aparat natychmiastowy',
    'cena': 459,
    'obrazek':
        'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Okulary przeciwsłoneczne',
    'cena': 129,
    'obrazek':
        'https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Półbuty zamszowe',
    'cena': 239,
    'obrazek':
        'https://images.unsplash.com/photo-1560343090-f0409e92791a?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Buty treningowe',
    'cena': 259,
    'obrazek':
        'https://images.unsplash.com/photo-1491553895911-0055eca6402d?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Perfumy',
    'cena': 389,
    'obrazek':
        'https://images.unsplash.com/photo-1585386959984-a4155224a1ad?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Smartwatch',
    'cena': 899,
    'obrazek':
        'https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Taboret drewniany',
    'cena': 149,
    'obrazek':
        'https://images.unsplash.com/photo-1503602642458-232111445657?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Laptop',
    'cena': 4299,
    'obrazek':
        'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400&h=300&fit=crop',
  },
  {
    'nazwa': 'Okulary w złotej oprawce',
    'cena': 179,
    'obrazek':
        'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=400&h=300&fit=crop',
  },
];

class Sklep extends StatefulWidget {
  const Sklep({super.key});

  @override
  State<Sklep> createState() => _SklepState();
}

class _SklepState extends State<Sklep> {
  final ScrollController kontroler = ScrollController();

  bool przewinieto = false;

  final Set<int> ulubione = {};

  @override
  void initState() {
    super.initState();

    kontroler.addListener(() {
      final bool nowaWartosc = kontroler.offset > 0;

      if (nowaWartosc != przewinieto) {
        setState(() {
          przewinieto = nowaWartosc;
        });
      }
    });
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

  @override
  void dispose() {
    kontroler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(przewinieto ? 'Przewinięto' : 'Sklep'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        
      ),
      body: CustomScrollView(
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
                itemCount: 5,
                separatorBuilder: (context, i) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  return GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Polecane ${i + 1}'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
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
                          produkty[i]['obrazek'],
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
                  'Galeria: ulubione ${ulubione.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1,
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
                        produkty[i]['obrazek'],
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.broken_image,
                            size: 40,
                            color: Colors.grey,
                          );
                        },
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
                                color: polubione ? Colors.red : Colors.black,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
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
                  leading: const Icon(Icons.shopping_cart),
                  title: Text(produkt['nazwa']),
                  trailing: Text('${produkt['cena']} zł'),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${produkt['nazwa']} - ${produkt['cena']} zł',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
