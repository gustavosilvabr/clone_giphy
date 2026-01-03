const String apiKey = 'VHUpOBYPpnAdRzNOYDl3kPamZlJjDe18';

Uri trendingApi() {
  return Uri.parse(
    'https://api.giphy.com/v1/gifs/trending'
    '?api_key=$apiKey'
    '&limit=24'
     '&lang=pt'
    '&rating=g',
  );
}

Uri searchApi(String search, int offset) {
  return Uri.parse(
    'https://api.giphy.com/v1/gifs/search'
    '?api_key=$apiKey'
    '&q=$search'
    '&limit=24'
    '&offset=$offset'
    '&rating=g'
    '&lang=pt'
    '&bundle=messaging_non_clips',
  );
}
