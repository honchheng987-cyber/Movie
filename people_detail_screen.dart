import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/people_detail_model.dart';
import '../services/people_service.dart';

class PeopleDetailScreen extends StatefulWidget {
  final String personId;
  const PeopleDetailScreen(this.personId, {super.key});

  @override
  State<PeopleDetailScreen> createState() => _PeopleDetailScreenState();
}

class _PeopleDetailScreenState extends State<PeopleDetailScreen> {

  final _service = PeopleService();
  late Future<PeopleDetail> _futureData = _service.get(widget.personId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Actor Detail")),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Center(
      child: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _futureData = _service.get(widget.personId);
          });
        },
        child: FutureBuilder<PeopleDetail>(
          future: _futureData,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(snapshot.error.toString()),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _futureData = _service.get(this.widget.personId);
                      });
                    },
                    child: Text("RETRY"),
                  ),
                ],
              );
            }
            if (snapshot.hasData) {
              final item = snapshot.data!;
              
              double screenWidth = MediaQuery.of(context).size.width;

              return ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth > 1000 ? (screenWidth - 1000) / 2 : 8,
                ),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: "https://image.tmdb.org/t/p/w500/${item.profilePath}",
                      placeholder: (_, _) => Container(color: Colors.grey),
                      errorWidget: (_, _, _) => Container(color: Colors.grey.shade800),
                      width: double.maxFinite,
                      height: 400,
                      fit: BoxFit.cover,
                    ),
                  ),
                  
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Department: ${item.knownForDepartment}"),
                    ),
                  ),
                  
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.cake),
                      title: Text("Birthday: ${item.birthday.year}-${item.birthday.month}-${item.birthday.day}"),
                      subtitle: Text("Place of Birth: ${item.placeOfBirth}"),
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Biography", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(item.biography.isNotEmpty ? item.biography : "No biography available."),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }
            return const CircularProgressIndicator();
          },
        ),
      ),
    );
  }
}