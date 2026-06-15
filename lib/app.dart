import 'package:flutter/material.dart';

import 'data/handoff_repository.dart';
import 'data/shared_preferences_handoff_repository.dart';
import 'screens/handoff_home_page.dart';
import 'state/handoff_page_inventory.dart';
import 'models/tool_credit_product.dart';
import 'theme/app_theme.dart';

class ToolHandoffApp extends StatelessWidget {
  const ToolHandoffApp({
    super.key,
    HandoffRepository? repository,
    List<ToolCreditOffer>? initialCreditOffers,
  })  : _repository = repository,
        _initialCreditOffers = initialCreditOffers;

  final HandoffRepository? _repository;
  final List<ToolCreditOffer>? _initialCreditOffers;

  @override
  Widget build(BuildContext context) {
    final repository = _repository ?? SharedPreferencesHandoffRepository();
    return MaterialApp(
      title: 'Tool Room Handoff Log',
      debugShowCheckedModeBanner: false,
      theme: ToolHandoffTheme.build(),
      home: HandoffHomePage(
        repository: repository,
        initialCreditOffers: _initialCreditOffers,
      ),
      routes: {
        for (final page in handoffPageInventory)
          page.routeName: (_) => HandoffHomePage(
                repository: repository,
                initialPageId: page.pageId,
                initialCreditOffers: _initialCreditOffers,
              ),
      },
    );
  }
}
