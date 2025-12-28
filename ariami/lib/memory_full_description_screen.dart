import 'package:flutter/material.dart';

class MemoryFullDescriptionScreen extends StatelessWidget {
  final Map<String, dynamic> memory;
  final String imagePath;
  final int index;

  const MemoryFullDescriptionScreen({
    super.key,
    required this.memory,
    required this.imagePath,
    required this.index,
  });

  String _getDescription(String title) {
    switch (title) {
      case 'Ханбоки день':
        return 'Замечательный день, когда мы решили примерить традиционные корейские ханбоки в колледже. Это было так весело и необычно! Все вокруг улыбались и фотографировались с нами. Мы чувствовали себя настоящими корейскими принцессами. В этот день мы поняли, как важно иногда выходить из зоны комфорта и пробовать что-то новое вместе.\n\nМы провели весь день, фотографируясь в разных местах кампуса, смеялись над тем, как неудобно ходить в этих красивых, но сложных одеждах. Это было одно из тех воспоминаний, которое всегда заставляет нас улыбаться, когда мы о нем вспоминаем.';
      case 'Поход в горы':
        return 'Наше незабываемое путешествие в горы Медеу в Алматы. Мы поднялись на самую вершину и наслаждались потрясающим видом. Воздух был свежий и чистый, а природа невероятно красивая.\n\nПо дороге мы пели песни, смеялись и делились мечтами. Это был день, когда мы почувствовали себя настоящими исследователями и ещё больше сблизились. Мы взяли с собой пикник и устроили небольшой перекус на вершине, любуясь открывающимся видом на город.\n\nЭтот поход научил нас, что самые красивые виды требуют усилий, чтобы их достичь, и что лучшие моменты в жизни часто приходят после небольших трудностей.';
      case 'Ночевка у Арианы':
        return 'Такая теплая и уютная ночевка у Арианы дома. Мы смотрели фильмы до утра, делились секретами и смеялись над глупыми шутками.\n\nГотовили вкусный ужин вместе, а потом ещё и ночной перекус. Это были те моменты простого человеческого счастья, которые запоминаются на всю жизнь.\n\nДружба - это когда можно быть собой и знать, что тебя примут любой. Мы говорили обо всем на свете: о мечтах, страхах, планах на будущее. Эта ночь укрепила нашу дружбу и показала, насколько мы важны друг для друга.\n\nИногда самые простые вещи - совместный ужин, просмотр фильма, разговоры до рассвета - становятся самыми ценными воспоминаниями.';
      default:
        return 'Прекрасное воспоминание, которое мы разделили вместе. Каждая наша встреча - это маленькое приключение, каждая фотография - это история нашей дружбы.\n\nМы создаем эти моменты вместе, и они становятся частью нашей общей истории. Эти воспоминания - как страницы в книге нашей дружбы, каждая из которых рассказывает свою уникальную историю.\n\nСо временем мы понимаем, что ценность этих моментов не в том, где мы были или что делали, а в том, что мы были вместе и делили эти переживания друг с другом.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final photoWidth = screenWidth - 40;
    final photoHeight = photoWidth * 1.5;

    final photoTopMargin = MediaQuery.of(context).padding.top + 20;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                expandedHeight: photoHeight + photoTopMargin,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      Positioned(
                        top: photoTopMargin,
                        left: 20,
                        right: 20,
                        child: Container(
                          height: photoHeight,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.asset(
                              imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey.shade200,
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.photo,
                                          size: 60,
                                          color: Colors.grey,
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'img${index + 1}.jpg',
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontFamily: 'Montserrat',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                pinned: true,
                floating: false,
                snap: false,
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20, top: 20),
                        child: Text(
                          memory['title']!,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Montserrat',
                            color: Colors.black,
                            height: 1.2,
                          ),
                        ),
                      ),

                      Text(
                        _getDescription(memory['title']!),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Montserrat',
                          color: Colors.grey,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  memory['location']!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Montserrat',
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),

                            Text(
                              memory['date']!,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Montserrat',
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 20,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}