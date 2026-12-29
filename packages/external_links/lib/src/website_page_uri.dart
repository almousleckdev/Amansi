Uri websitePageUri({required String baseUrl, required String language, required String path}) =>
    Uri.parse('$baseUrl/$language$path');
