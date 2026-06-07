import 'services/api_service.dart';

void testApi() async {

  final menus =
      await ApiService.getMenus();

  print(menus);
}