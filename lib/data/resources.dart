import 'dart:convert';
import 'package:http/http.dart' as http;

class Resource {
  final String title, author;
  const Resource(this.title,this.author);
}

class ResourceService {
  static const fallback=[
    Resource('Search your local library for caregiver resources','Offline suggestion'),
    Resource('Ask your care team for recommended reading','Offline suggestion'),
  ];
  final http.Client client;
  ResourceService(this.client);
  Future<List<Resource>> fetch() async {
    final uri=Uri.https('openlibrary.org','/search.json',{
      'q':'autism caregivers','limit':'12','fields':'title,author_name'});
    final response=await client.get(uri).timeout(const Duration(seconds:10));
    if(response.statusCode!=200) throw StateError('Resource service unavailable');
    final parsed=jsonDecode(response.body) as Map<String,dynamic>;
    final docs=parsed['docs'] as List<dynamic>;
    return docs.map((record){
      final m=record as Map<String,dynamic>;
      final authors=m['author_name'] as List<dynamic>?;
      return Resource(m['title'] as String? ?? 'Untitled',
        authors?.whereType<String>().join(', ') ?? 'Author not listed');
    }).toList();
  }
}
