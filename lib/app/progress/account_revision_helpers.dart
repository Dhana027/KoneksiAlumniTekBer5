/// Shared navigation helpers for the Account section.
///
/// Keep the account landing screen as the single return destination for all
/// ACC detail pages. This file intentionally has no dependency on AppState so
/// it can be imported by both app_state.dart and app_view.dart.
const String accountOverviewScreen = 'ACC-01';

/// Returns true for account sub-pages that should go directly to ACC-01
/// when the user presses the back arrow / Android back button.
bool isAccountDetailScreen(String screen) {
  return screen.startsWith('ACC-') && screen != accountOverviewScreen;
}
