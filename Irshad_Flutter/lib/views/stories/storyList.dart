import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/providers/StoreProvider.dart';
import 'package:my_irsad_template_last/views/stories/TiendaItem.dart';
import '../../contant.dart';
import '../../models/Tienda.dart';
import 'storyItem.dart';
import 'package:provider/provider.dart';

class StoryList extends StatefulWidget {
  const StoryList({super.key});

  @override
  State<StoryList> createState() => _StoryListState();
}

class _StoryListState extends State<StoryList>
    with SingleTickerProviderStateMixin {
  int selectedIndex = 0;
  final List<Map<String, dynamic>> stories = [
    {'title': 'Bakı şəhəri', 'count': 27},
    {'title': 'Bölgələr üzrə', 'count': 15},
    {'title': 'Servis mərkəzi', 'count': 10},
  ];
  int statusCode = 1;
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final storeProvider = Provider.of<StoreProvider>(context, listen: false);
      storeProvider.getOnlyBaku();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StoreProvider>(context);

    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            Container(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(10),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ConstantData.baseColor,
                            ),
                            child: Icon(Icons.arrow_back_ios_new, size: 17),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 110),
                          child: Text(
                            'Magazalar',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: stories.length,
                itemBuilder: (context, index) {
                  final story = stories[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: GestureDetector(
                      child: Storyitem(
                        title: story['title'] as String,
                        count: story['count'] as int,
                        isSelected: selectedIndex == index ? true : false,
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                            statusCode = index + 1;
                          });
                          provider.getwithStatucCodeTienda(statusCode);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

            Expanded(
              child: ListView.builder(
                itemCount: provider.stores?.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    child: Tiendaitem(tienda: provider.stores[index]),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/MagazalarDetail',
                        arguments: provider.stores[index],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
