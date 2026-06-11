import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lyrics/screens/bhajan.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import 'addBhajan.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final RefreshController _refreshController = RefreshController(initialRefresh: false);

  final List<DocumentSnapshot> bhajans = [];

  bool isLoading = false;
  bool hasMore = true;

  DocumentSnapshot? lastDocument;

  final int pageSize = 10;

  String keyword = '';

  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Krishna Bhajan',
    'Meera Bai',
    'Holi',
  ];

  Future<void> _onRefresh() async {
    lastDocument = null;
    hasMore = true;
    bhajans.clear();

    await fetchBhajans();

    _refreshController.refreshCompleted();
  }

  Future<void> _onLoading() async {
    if (hasMore) {
      await fetchBhajans();
      _refreshController.loadComplete();
    } else {
      _refreshController.loadNoData();
    }
  }

  @override
  void initState() {
    super.initState();

    fetchBhajans();

  }

  Future<void> fetchBhajans({bool isRefresh = false}) async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      if (isRefresh) {
        bhajans.clear();
        lastDocument = null;
        hasMore = true;
      }

      Query query = FirebaseFirestore.instance
          .collection('bhajans')
          .orderBy('createdAt', descending: true)
          .limit(pageSize);

      // CATEGORY FILTERS
      if (selectedCategory == 'Krishna Bhajan') {
        query = query.where(
          'godCategory',
          isEqualTo: 'krishna',
        );
      }

      if (selectedCategory == 'Meera Bai') {
        query = query.where(
          'festivalCategory',
          isEqualTo: 'meera bai',
        );
      }

      if (selectedCategory == 'Holi') {
        query = query.where(
          'festivalCategory',
          isEqualTo: 'holi',
        );
      }

      // PAGINATION
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument!);
      }

      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        lastDocument = snapshot.docs.last;

        bhajans.addAll(snapshot.docs);
      }

      if (snapshot.docs.length < pageSize) {
        hasMore = false;
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    setState(() {
      isLoading = false;
    });
  }

  // SEARCH FILTER
  List<DocumentSnapshot> get filteredBhajans {
    if (keyword.isEmpty) return bhajans;

    return bhajans.where((doc) {
      final data = doc.data() as Map<String, dynamic>;

      final englishName =
          data['name']?.toString().toLowerCase() ?? '';

      final hindiName =
          data['hindiName']?.toString().toLowerCase() ?? '';

      final singer =
          data['singer']?.toString().toLowerCase() ?? '';

      final search = keyword.toLowerCase();

      return englishName.contains(search) ||
          hindiName.contains(search) ||
          singer.contains(search);
    }).toList();
  }

  TextSpan highlightKeyword(
      String text,
      String keyword,
      ) {
    if (keyword.isEmpty) {
      return TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    final matches = RegExp(
      keyword,
      caseSensitive: false,
    ).allMatches(text);

    if (matches.isEmpty) {
      return TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
        ),
      );
    }

    List<TextSpan> children = [];

    int lastMatchEnd = 0;

    for (Match match in matches) {
      if (match.start > lastMatchEnd) {
        children.add(
          TextSpan(
            text: text.substring(
              lastMatchEnd,
              match.start,
            ),
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
        );
      }

      children.add(
        TextSpan(
          text: text.substring(
            match.start,
            match.end,
          ),
          style: const TextStyle(
            color: Colors.yellow,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < text.length) {
      children.add(
        TextSpan(
          text: text.substring(lastMatchEnd),
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
      );
    }

    return TextSpan(children: children);
  }

  @override
  void dispose() {
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            'assets/background.jpg',
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Container(
              color: Colors.black.withOpacity(0.45),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 55),

                  const Text(
                    'Lyrics',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SEARCH BAR
                  SizedBox(
                    height: 52,
                    child: TextFormField(
                      onChanged: (value) {
                        setState(() {
                          keyword = value;
                        });
                      },
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor:
                        Colors.white.withOpacity(
                          0.12,
                        ),
                        hintText:
                        'Search bhajan...',
                        hintStyle:
                        const TextStyle(
                          color: Colors.white70,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.white,
                        ),
                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(
                            18,
                          ),
                          borderSide:
                          BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // CATEGORY LIST
                  SizedBox(
                    height: 42,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];

                        final isSelected = selectedCategory == category;

                        return GestureDetector(
                          onTap: () async {
                            setState(() {
                              selectedCategory =
                                  category;
                            });

                            await _onRefresh();
                          },
                          child: Container(
                            margin:
                            const EdgeInsets.only(
                              right: 10,
                            ),
                            padding:
                            const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration:
                            BoxDecoration(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white
                                  .withOpacity(
                                0.15,
                              ),
                              borderRadius:
                              BorderRadius.circular(
                                25,
                              ),
                            ),
                            child: Text(
                              category,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.black
                                    : Colors.white,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // LIST
                  Expanded(
                    child: SmartRefresher(
                      controller: _refreshController,
                      enablePullDown: true,
                      enablePullUp: hasMore,
                      onRefresh: _onRefresh,
                      onLoading: _onLoading,
                      child: filteredBhajans.isEmpty && !isLoading
                          ? const Center(
                        child: Text(
                          'No Bhajans Found',
                          style: TextStyle(
                            color:
                            Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      )
                          : ListView.builder(
                        controller: _scrollController,
                        itemCount: filteredBhajans.length + 1,
                        itemBuilder: (context, index) {
                          if (index < filteredBhajans.length) {
                            final data = filteredBhajans[index].data() as Map<String, dynamic>;
                    
                            return Card(
                              color: Colors.white.withOpacity(0.12,),
                              elevation: 0,
                              margin:
                              const EdgeInsets.only(
                                bottom: 15,
                              ),
                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(
                                  20,
                                ),
                              ),
                              child:
                              ListTile(
                                contentPadding:
                                const EdgeInsets.all(
                                  12,
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) =>
                                          Bhajan(
                                            data['hindiName'] ??
                                                '',
                                            data['bhajan'] ??
                                                '',
                                          ),
                                    ),
                                  );
                                },
                                leading:
                                ClipRRect(
                                  borderRadius:
                                  BorderRadius.circular(
                                    14,
                                  ),
                                  child:
                                  Image.network(
                                    data['image'] ??
                                        '',
                                    width: 75,
                                    height: 75,
                                    fit: BoxFit
                                        .cover,
                                    errorBuilder:
                                        (
                                        context,
                                        error,
                                        stackTrace,
                                        ) {
                                      return Container(
                                        width:
                                        75,
                                        height:
                                        75,
                                        color:
                                        Colors.grey,
                                        child:
                                        const Icon(
                                          Icons
                                              .music_note,
                                          color:
                                          Colors.white,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                    
                                title:
                                Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                                  children: [
                                    RichText(
                                      text:
                                      highlightKeyword(
                                        data['name'] ??
                                            '',
                                        keyword,
                                      ),
                                    ),
                    
                                    const SizedBox(
                                      height:
                                      5,
                                    ),
                    
                                    RichText(
                                      text:
                                      highlightKeyword(
                                        data['hindiName'] ??
                                            '',
                                        keyword,
                                      ),
                                    ),
                                  ],
                                ),
                    
                                subtitle:
                                Padding(
                                  padding:
                                  const EdgeInsets.only(
                                    top:
                                    8,
                                  ),
                                  child:
                                  RichText(
                                    text:
                                    highlightKeyword(
                                      data['singer'] ??
                                          '',
                                      keyword,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }
                    
                          // return hasMore
                          //     ? const Padding(
                          //   padding:
                          //   EdgeInsets.all(
                          //     20,
                          //   ),
                          //   child:
                          //   Center(
                          //     child:
                          //     CircularProgressIndicator(),
                          //   ),
                          // )
                          //     : const SizedBox();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddBhajanPage(),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}