import 'package:flutter/widgets.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_01_splash_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_02_landing_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_03_login_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_04_login_failed_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_05_forgot_password_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_06_reset_sent_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_07_select_role_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_08_student_identity_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_09_alumni_identity_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_10_secure_account_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_11_email_verification_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/figma_auth_12_verification_success_screen.dart';
import 'package:fp_tekber_kel5/features/home_notifications/screens/figma_home_01_dashboard_screen.dart';
import 'package:fp_tekber_kel5/features/home_notifications/screens/figma_home_02_notifications_screen.dart';
import 'package:fp_tekber_kel5/features/home_notifications/screens/figma_home_03_notification_detail_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_01_settings_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_02_personal_info_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_03_edit_personal_info_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_04_alumni_education_career_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_05_student_education_career_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_06_cv_empty_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_07_cv_uploaded_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_08_cv_preview_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_09_privacy_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_10_notification_preferences_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_11_change_password_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/figma_account_12_logout_confirmation.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_01_talent_pool_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_02_talent_detail_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_03_alumni_list_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_04_alumni_search_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_05_skill_search_results_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_06_name_company_results_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_07_alumni_filter_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_08_active_filters_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_09_filtered_results_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_10_alumni_profile_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_11_no_alumni_found_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/figma_directory_12_load_error_screen.dart';
import 'package:fp_tekber_kel5/features/portfolio/screens/figma_portfolio_01_list_screen.dart';
import 'package:fp_tekber_kel5/features/portfolio/screens/figma_portfolio_02_detail_screen.dart';
import 'package:fp_tekber_kel5/features/portfolio/screens/figma_portfolio_03_create_screen.dart';
import 'package:fp_tekber_kel5/features/portfolio/screens/figma_portfolio_04_edit_screen.dart';
import 'package:fp_tekber_kel5/features/portfolio/screens/figma_portfolio_05_delete_confirmation.dart';
import 'package:fp_tekber_kel5/features/mentoring/screens/figma_mentoring_01_hub_screen.dart';
import 'package:fp_tekber_kel5/features/mentoring/screens/figma_mentoring_02_request_form_screen.dart';
import 'package:fp_tekber_kel5/features/mentoring/screens/figma_mentoring_03_request_confirmation_screen.dart';
import 'package:fp_tekber_kel5/features/mentoring/screens/figma_mentoring_04_my_requests_screen.dart';
import 'package:fp_tekber_kel5/features/mentoring/screens/figma_mentoring_05_request_detail_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/figma_job_01_referral_list_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/figma_job_02_job_detail_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/figma_job_03_referral_request_form_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/figma_job_04_referral_confirmation_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/figma_job_05_my_requests_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/figma_job_06_referral_status_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/figma_job_07_create_job_screen.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/screens/figma_ikasi_01_activity_list_screen.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/screens/figma_ikasi_02_activity_detail_screen.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/screens/figma_ikasi_03_create_activity_screen.dart';

class AppRouter {
  AppRouter._();
  static const initialRoute = '/authentication/auth_01';
  static final Map<String, WidgetBuilder> routes = {
    '/authentication/auth_01': (_) => const FigmaAuth01SplashScreen(),
    '/authentication/auth_02': (_) => const FigmaAuth02LandingScreen(),
    '/authentication/auth_03': (_) => const FigmaAuth03LoginScreen(),
    '/authentication/auth_04': (_) => const FigmaAuth04LoginFailedScreen(),
    '/authentication/auth_05': (_) => const FigmaAuth05ForgotPasswordScreen(),
    '/authentication/auth_06': (_) => const FigmaAuth06ResetSentScreen(),
    '/authentication/auth_07': (_) => const FigmaAuth07SelectRoleScreen(),
    '/authentication/auth_08': (_) => const FigmaAuth08StudentIdentityScreen(),
    '/authentication/auth_09': (_) => const FigmaAuth09AlumniIdentityScreen(),
    '/authentication/auth_10': (_) => const FigmaAuth10SecureAccountScreen(),
    '/authentication/auth_11': (_) =>
        const FigmaAuth11EmailVerificationScreen(),
    '/authentication/auth_12': (_) =>
        const FigmaAuth12VerificationSuccessScreen(),
    '/home_notifications/home_01': (_) => const FigmaHome01DashboardScreen(),
    '/home_notifications/home_02': (_) =>
        const FigmaHome02NotificationsScreen(),
    '/home_notifications/home_03': (_) =>
        const FigmaHome03NotificationDetailScreen(),
    '/account/acc_01': (_) => const FigmaAccount01SettingsScreen(),
    '/account/acc_02': (_) => const FigmaAccount02PersonalInfoScreen(),
    '/account/acc_03': (_) => const FigmaAccount03EditPersonalInfoScreen(),
    '/account/acc_04': (_) => const FigmaAccount04AlumniEducationCareerScreen(),
    '/account/acc_05': (_) =>
        const FigmaAccount05StudentEducationCareerScreen(),
    '/account/acc_06': (_) => const FigmaAccount06CvEmptyScreen(),
    '/account/acc_07': (_) => const FigmaAccount07CvUploadedScreen(),
    '/account/acc_08': (_) => const FigmaAccount08CvPreviewScreen(),
    '/account/acc_09': (_) => const FigmaAccount09PrivacyScreen(),
    '/account/acc_10': (_) =>
        const FigmaAccount10NotificationPreferencesScreen(),
    '/account/acc_11': (_) => const FigmaAccount11ChangePasswordScreen(),
    '/account/acc_12': (_) => const FigmaAccount12LogoutConfirmation(),
    '/directory/dir_01': (_) => const FigmaDirectory01TalentPoolScreen(),
    '/directory/dir_02': (_) => const FigmaDirectory02TalentDetailScreen(),
    '/directory/dir_03': (_) => const FigmaDirectory03AlumniListScreen(),
    '/directory/dir_04': (_) => const FigmaDirectory04AlumniSearchScreen(),
    '/directory/dir_05': (_) =>
        const FigmaDirectory05SkillSearchResultsScreen(),
    '/directory/dir_06': (_) =>
        const FigmaDirectory06NameCompanyResultsScreen(),
    '/directory/dir_07': (_) => const FigmaDirectory07AlumniFilterScreen(),
    '/directory/dir_08': (_) => const FigmaDirectory08ActiveFiltersScreen(),
    '/directory/dir_09': (_) => const FigmaDirectory09FilteredResultsScreen(),
    '/directory/dir_10': (_) => const FigmaDirectory10AlumniProfileScreen(),
    '/directory/dir_11': (_) => const FigmaDirectory11NoAlumniFoundScreen(),
    '/directory/dir_12': (_) => const FigmaDirectory12LoadErrorScreen(),
    '/portfolio/prt_01': (_) => const FigmaPortfolio01ListScreen(),
    '/portfolio/prt_02': (_) => const FigmaPortfolio02DetailScreen(),
    '/portfolio/prt_03': (_) => const FigmaPortfolio03CreateScreen(),
    '/portfolio/prt_04': (_) => const FigmaPortfolio04EditScreen(),
    '/portfolio/prt_05': (_) => const FigmaPortfolio05DeleteConfirmation(),
    '/mentoring/men_01': (_) => const FigmaMentoring01HubScreen(),
    '/mentoring/men_02': (_) => const FigmaMentoring02RequestFormScreen(),
    '/mentoring/men_03': (_) =>
        const FigmaMentoring03RequestConfirmationScreen(),
    '/mentoring/men_04': (_) => const FigmaMentoring04MyRequestsScreen(),
    '/mentoring/men_05': (_) => const FigmaMentoring05RequestDetailScreen(),
    '/job_referral/job_01': (_) => const FigmaJob01ReferralListScreen(),
    '/job_referral/job_02': (_) => const FigmaJob02JobDetailScreen(),
    '/job_referral/job_03': (_) => const FigmaJob03ReferralRequestFormScreen(),
    '/job_referral/job_04': (_) => const FigmaJob04ReferralConfirmationScreen(),
    '/job_referral/job_05': (_) => const FigmaJob05MyRequestsScreen(),
    '/job_referral/job_06': (_) => const FigmaJob06ReferralStatusScreen(),
    '/job_referral/job_07': (_) => const FigmaJob07CreateJobScreen(),
    '/ikasi_activities/iks_01': (_) => const FigmaIkasi01ActivityListScreen(),
    '/ikasi_activities/iks_02': (_) => const FigmaIkasi02ActivityDetailScreen(),
    '/ikasi_activities/iks_03': (_) => const FigmaIkasi03CreateActivityScreen(),
  };
}
