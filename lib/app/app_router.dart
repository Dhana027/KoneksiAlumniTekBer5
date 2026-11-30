import 'package:flutter/widgets.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_01_splash_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_02_landing_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_03_login_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_04_login_failed_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_05_forgot_password_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_06_reset_sent_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_07_select_role_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_08_student_identity_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_09_alumni_identity_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_10_secure_account_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_11_email_otp_screen.dart';
import 'package:fp_tekber_kel5/features/authentication/screens/auth_12_verification_success_screen.dart';
import 'package:fp_tekber_kel5/features/home_notifications/screens/home_01_dashboard_screen.dart';
import 'package:fp_tekber_kel5/features/home_notifications/screens/home_02_notifications_screen.dart';
import 'package:fp_tekber_kel5/features/home_notifications/screens/home_03_notification_detail_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_01_settings_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_02_personal_info_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_03_edit_personal_info_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_04_alumni_education_career_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_05_student_education_career_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_06_cv_empty_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_07_cv_uploaded_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_08_cv_preview_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_09_privacy_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_10_notification_preferences_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_11_change_password_screen.dart';
import 'package:fp_tekber_kel5/features/account/screens/account_12_logout_confirmation.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_01_talent_pool_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_02_talent_detail_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_03_alumni_list_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_04_alumni_search_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_05_skill_search_results_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_06_name_company_results_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_07_alumni_filter_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_08_active_filters_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_09_filtered_results_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_10_alumni_profile_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_11_no_alumni_found_screen.dart';
import 'package:fp_tekber_kel5/features/directory/screens/directory_12_load_error_screen.dart';
import 'package:fp_tekber_kel5/features/portfolio/models/portfolio.dart';
import 'package:fp_tekber_kel5/features/portfolio/screens/portfolio_01_list_screen.dart';
import 'package:fp_tekber_kel5/features/portfolio/screens/portfolio_02_detail_screen.dart';
import 'package:fp_tekber_kel5/features/portfolio/screens/portfolio_03_create_screen.dart';
import 'package:fp_tekber_kel5/features/portfolio/screens/portfolio_04_edit_screen.dart';
import 'package:fp_tekber_kel5/features/mentoring/screens/mentoring_01_hub_screen.dart';
import 'package:fp_tekber_kel5/features/mentoring/screens/mentoring_02_request_form_screen.dart';
import 'package:fp_tekber_kel5/features/mentoring/screens/mentoring_03_request_confirmation_screen.dart';
import 'package:fp_tekber_kel5/features/mentoring/screens/mentoring_04_my_requests_screen.dart';
import 'package:fp_tekber_kel5/features/mentoring/screens/mentoring_05_request_detail_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/job_01_referrals_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/job_02_detail_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/job_03_referral_form_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/job_04_referral_confirmation_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/job_05_submissions_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/job_06_referral_status_screen.dart';
import 'package:fp_tekber_kel5/features/job_referral/screens/job_07_add_referral_screen.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/screens/ikasi_01_activity_list_screen.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/screens/ikasi_02_activity_detail_screen.dart';
import 'package:fp_tekber_kel5/features/ikasi_activities/screens/ikasi_03_create_activity_screen.dart';

class AppRouter {
  AppRouter._();

  static const String initialRoute = '/authentication/auth_01';

  static final Map<String, WidgetBuilder> routes = {
    '/authentication/auth_01': (_) => const Auth01SplashScreen(),
    '/authentication/auth_02': (_) => const Auth02LandingScreen(),
    '/authentication/auth_03': (_) => const Auth03LoginScreen(),
    '/authentication/auth_04': (_) => const Auth04LoginFailedScreen(),
    '/authentication/auth_05': (_) => const Auth05ForgotPasswordScreen(),
    '/authentication/auth_06': (_) => const Auth06ResetSentScreen(),
    '/authentication/auth_07': (_) => const Auth07SelectRoleScreen(),
    '/authentication/auth_08': (_) => const Auth08StudentIdentityScreen(),
    '/authentication/auth_09': (_) => const Auth09AlumniIdentityScreen(),
    '/authentication/auth_10': (_) => const Auth10SecureAccountScreen(),
    '/authentication/auth_11': (_) => const Auth11EmailOtpScreen(),
    '/authentication/auth_12': (_) => const Auth12VerificationSuccessScreen(),
    '/home_notifications/home_01': (_) => const Home01DashboardScreen(),
    '/home_notifications/home_02': (_) => const Home02NotificationsScreen(),
    '/home_notifications/home_03': (_) => const Home03NotificationDetailScreen(),
    '/account/acc_01': (_) => const Account01SettingsScreen(),
    '/account/acc_02': (_) => const Account02PersonalInfoScreen(),
    '/account/acc_03': (_) => const Account03EditPersonalInfoScreen(),
    '/account/acc_04': (_) => const Account04AlumniEducationCareerScreen(),
    '/account/acc_05': (_) => const Account05StudentEducationCareerScreen(),
    '/account/acc_06': (_) => const Account06CvEmptyScreen(),
    '/account/acc_07': (_) => const Account07CvUploadedScreen(),
    '/account/acc_08': (_) => const Account08CvPreviewScreen(),
    '/account/acc_09': (_) => const Account09PrivacyScreen(),
    '/account/acc_10': (_) => const Account10NotificationPreferencesScreen(),
    '/account/acc_11': (_) => const Account11ChangePasswordScreen(),
    '/account/acc_12': (_) => const Account12LogoutConfirmation(),
    '/directory/dir_01': (_) => const Directory01TalentPoolScreen(),
    '/directory/dir_02': (_) => const Directory02TalentDetailScreen(),
    '/directory/dir_03': (_) => const Directory03AlumniListScreen(),
    '/directory/dir_04': (_) => const Directory04AlumniSearchScreen(),
    '/directory/dir_05': (_) => const Directory05SkillSearchResultsScreen(),
    '/directory/dir_06': (_) => const Directory06NameCompanyResultsScreen(),
    '/directory/dir_07': (_) => const Directory07AlumniFilterScreen(),
    '/directory/dir_08': (_) => const Directory08ActiveFiltersScreen(),
    '/directory/dir_09': (_) => const Directory09FilteredResultsScreen(),
    '/directory/dir_10': (_) => const Directory10AlumniProfileScreen(),
    '/directory/dir_11': (_) => const Directory11NoAlumniFoundScreen(),
    '/directory/dir_12': (_) => const Directory12LoadErrorScreen(),
    '/portfolio/prt_01': (_) => const PortfolioListScreen(),
    '/portfolio/prt_02': (context) => PortfolioDetailScreen(
          portfolio: ModalRoute.of(context)!.settings.arguments! as Portfolio,
        ),
    '/portfolio/prt_03': (_) => const PortfolioCreateScreen(),
    '/portfolio/prt_04': (context) => PortfolioEditScreen(
          portfolio: ModalRoute.of(context)!.settings.arguments! as Portfolio,
        ),
    '/mentoring/men_01': (_) => const Mentoring01HubScreen(),
    '/mentoring/men_02': (_) => const Mentoring02RequestFormScreen(),
    '/mentoring/men_03': (_) => const Mentoring03RequestConfirmationScreen(),
    '/mentoring/men_04': (_) => const Mentoring04MyRequestsScreen(),
    '/mentoring/men_05': (_) => const Mentoring05RequestDetailScreen(),
    '/job_referral/job_01': (_) => const JobReferralsScreen(),
    '/job_referral/job_02': (_) => const JobDetailScreen(),
    '/job_referral/job_03': (_) => const ReferralFormScreen(),
    '/job_referral/job_04': (_) => const ReferralConfirmationScreen(),
    '/job_referral/job_05': (_) => const ReferralSubmissionsScreen(),
    '/job_referral/job_06': (_) => const ReferralStatusScreen(),
    '/job_referral/job_07': (_) => const AddJobReferralScreen(),
    '/ikasi_activities/iks_01': (_) => const Ikasi01ActivityListScreen(),
    '/ikasi_activities/iks_02': (_) => const Ikasi02ActivityDetailScreen(),
    '/ikasi_activities/iks_03': (_) => const Ikasi03CreateActivityScreen(),
  };
}
