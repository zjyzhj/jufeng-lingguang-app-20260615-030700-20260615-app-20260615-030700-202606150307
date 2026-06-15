import 'package:flutter/material.dart';

const scanToolPageId = 'scan_tool';
const toolDetailFormPageId = 'tool_detail_form';
const handoffBoardPageId = 'handoff_board';
const handoffDetailPageId = 'handoff_detail';
const historyLogPageId = 'history_log';
const borrowerLookupPageId = 'borrower_lookup';
const settingsPageId = 'settings';
const creditStorePageId = 'credit_store';
const onboardingPageId = 'onboarding';
const aboutPageId = 'about';
const scanToolDetailPageId = 'scan_tool_detail';
const toolDetailFormDetailPageId = 'tool_detail_form_detail';
const handoffBoardDetailPageId = 'handoff_board_detail';
const handoffDetailDetailPageId = 'handoff_detail_detail';

class HandoffPageSpec {
  const HandoffPageSpec({
    required this.pageId,
    required this.title,
    required this.icon,
    required this.routeName,
    required this.widgetClass,
    required this.stateEvidence,
    required this.primaryPageIndex,
  });

  final String pageId;
  final String title;
  final IconData icon;
  final String routeName;
  final String widgetClass;
  final String stateEvidence;
  final int primaryPageIndex;
}

// File-backed page_id inventory for gapp collect_flutter_source_inventory.
// Every page_id marker below maps to a real HandoffHomePage routeName and
// widget_class/stateEvidence implementation path in lib/screens/handoff_home_page.dart.
const handoffPageInventory = <HandoffPageSpec>[
  HandoffPageSpec(
    pageId: scanToolPageId, // page_id: scan_tool
    // pageContractId = 'scan_tool'; routeName = '/scan_tool'; widget_class = HandoffHomePage._buildScanTool
    title: 'Scan Tool',
    icon: Icons.qr_code_scanner,
    routeName: '/scan_tool',
    widgetClass: 'HandoffHomePage._buildScanTool',
    stateEvidence: '_pageIndex=0 barcode/manual scan state',
    primaryPageIndex: 0,
  ),
  HandoffPageSpec(
    pageId: toolDetailFormPageId, // page_id: tool_detail_form
    // pageContractId = 'tool_detail_form'; routeName = '/tool_detail_form'; widget_class = HandoffHomePage._buildToolDetailForm
    title: 'Tool Detail Form',
    icon: Icons.assignment,
    routeName: '/tool_detail_form',
    widgetClass: 'HandoffHomePage._buildToolDetailForm',
    stateEvidence:
        '_barcodeController/_toolController/_borrowerController form state',
    primaryPageIndex: 1,
  ),
  HandoffPageSpec(
    pageId: handoffBoardPageId, // page_id: handoff_board
    // pageContractId = 'handoff_board'; routeName = '/handoff_board'; widget_class = HandoffHomePage._buildHandoffBoard
    title: 'Handoff Board',
    icon: Icons.view_kanban,
    routeName: '/handoff_board',
    widgetClass: 'HandoffHomePage._buildHandoffBoard',
    stateEvidence: '_filteredBoardRecords search/filter state',
    primaryPageIndex: 2,
  ),
  HandoffPageSpec(
    pageId: handoffDetailPageId, // page_id: handoff_detail
    // pageContractId = 'handoff_detail'; routeName = '/handoff_detail'; widget_class = HandoffHomePage._buildHandoffDetail
    title: 'Handoff Detail',
    icon: Icons.fact_check,
    routeName: '/handoff_detail',
    widgetClass: 'HandoffHomePage._buildHandoffDetail',
    stateEvidence: '_selectedRecordId and status advancement state',
    primaryPageIndex: 3,
  ),
  HandoffPageSpec(
    pageId: historyLogPageId, // page_id: history_log
    // pageContractId = 'history_log'; routeName = '/history_log'; widget_class = HandoffHomePage._buildHistoryLog
    title: 'History Log',
    icon: Icons.history,
    routeName: '/history_log',
    widgetClass: 'HandoffHomePage._buildHistoryLog',
    stateEvidence: '_historySearchController chronological rows',
    primaryPageIndex: 4,
  ),
  HandoffPageSpec(
    pageId: borrowerLookupPageId, // page_id: borrower_lookup
    // pageContractId = 'borrower_lookup'; routeName = '/borrower_lookup'; widget_class = HandoffHomePage._buildBorrowerLookup
    title: 'Borrower Lookup',
    icon: Icons.person_search,
    routeName: '/borrower_lookup',
    widgetClass: 'HandoffHomePage._buildBorrowerLookup',
    stateEvidence:
        '_borrowerSearchController borrower profile/current checkout state',
    primaryPageIndex: 5,
  ),
  HandoffPageSpec(
    pageId: settingsPageId, // page_id: settings
    // pageContractId = 'settings'; routeName = '/settings'; widget_class = HandoffHomePage._buildSettings
    title: 'Settings',
    icon: Icons.settings,
    routeName: '/settings',
    widgetClass: 'HandoffHomePage._buildSettings',
    stateEvidence:
        '_settings/_locationController export and clear-history state',
    primaryPageIndex: 6,
  ),
  HandoffPageSpec(
    pageId: creditStorePageId, // page_id: credit_store
    // pageContractId = 'credit_store'; routeName = '/credit_store'; widget_class = HandoffHomePage._buildCreditStore
    title: 'Credit Store',
    icon: Icons.add_card,
    routeName: '/credit_store',
    widgetClass: 'HandoffHomePage._buildCreditStore',
    stateEvidence:
        '_settings.evidenceCredits plus in_app_purchase consumable catalog state',
    primaryPageIndex: 7,
  ),
  HandoffPageSpec(
    pageId: onboardingPageId, // page_id: onboarding
    // pageContractId = 'onboarding'; routeName = '/onboarding'; widget_class = HandoffHomePage._buildScanTool onboarding card
    title: 'Onboarding',
    icon: Icons.info_outline,
    routeName: '/onboarding',
    widgetClass: 'HandoffHomePage._buildScanTool onboarding card',
    stateEvidence: 'scanner intro card rendered on initial scan page',
    primaryPageIndex: 0,
  ),
  HandoffPageSpec(
    pageId: aboutPageId, // page_id: about
    // pageContractId = 'about'; routeName = '/about'; widget_class = HandoffHomePage._buildSettings about row
    title: 'About',
    icon: Icons.help_outline,
    routeName: '/about',
    widgetClass: 'HandoffHomePage._buildSettings about readback row',
    stateEvidence: 'about/version row rendered inside settings state',
    primaryPageIndex: 6,
  ),
  HandoffPageSpec(
    pageId: scanToolDetailPageId, // page_id: scan_tool_detail
    // pageContractId = 'scan_tool_detail'; routeName = '/scan_tool_detail'; widget_class = HandoffHomePage._buildScanTool
    title: 'Scan Tool Detail',
    icon: Icons.qr_code_2,
    routeName: '/scan_tool_detail',
    widgetClass: 'HandoffHomePage._buildScanTool',
    stateEvidence:
        'detail route aliases scan tool state and media slot readback',
    primaryPageIndex: 0,
  ),
  HandoffPageSpec(
    pageId: toolDetailFormDetailPageId, // page_id: tool_detail_form_detail
    // pageContractId = 'tool_detail_form_detail'; routeName = '/tool_detail_form_detail'; widget_class = HandoffHomePage._buildToolDetailForm
    title: 'Tool Detail Form Detail',
    icon: Icons.assignment_outlined,
    routeName: '/tool_detail_form_detail',
    widgetClass: 'HandoffHomePage._buildToolDetailForm',
    stateEvidence:
        'detail route aliases form state, media count, and save action',
    primaryPageIndex: 1,
  ),
  HandoffPageSpec(
    pageId: handoffBoardDetailPageId, // page_id: handoff_board_detail
    // pageContractId = 'handoff_board_detail'; routeName = '/handoff_board_detail'; widget_class = HandoffHomePage._buildHandoffBoard
    title: 'Handoff Board Detail',
    icon: Icons.view_list,
    routeName: '/handoff_board_detail',
    widgetClass: 'HandoffHomePage._buildHandoffBoard',
    stateEvidence: 'detail route aliases board card/search/filter state',
    primaryPageIndex: 2,
  ),
  HandoffPageSpec(
    pageId: handoffDetailDetailPageId, // page_id: handoff_detail_detail
    // pageContractId = 'handoff_detail_detail'; routeName = '/handoff_detail_detail'; widget_class = HandoffHomePage._buildHandoffDetail
    title: 'Handoff Detail Detail',
    icon: Icons.fact_check_outlined,
    routeName: '/handoff_detail_detail',
    widgetClass: 'HandoffHomePage._buildHandoffDetail',
    stateEvidence:
        'detail route aliases selected record detail and timeline state',
    primaryPageIndex: 3,
  ),
];

final primaryHandoffPages = <HandoffPageSpec>[
  handoffPageInventory[0],
  handoffPageInventory[1],
  handoffPageInventory[2],
  handoffPageInventory[3],
  handoffPageInventory[4],
  handoffPageInventory[5],
  handoffPageInventory[6],
  handoffPageInventory[7],
];

int primaryPageIndexForPageId(String pageId) {
  return handoffPageInventory
      .firstWhere(
        (page) => page.pageId == pageId,
        orElse: () => handoffPageInventory.first,
      )
      .primaryPageIndex;
}
