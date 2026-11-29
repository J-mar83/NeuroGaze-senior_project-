import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/models/patient.dart';
import 'package:mobile_app/routers/app_routes.dart';
import 'package:mobile_app/screens/basicApp/sucess_pass_screen.dart';
import 'package:mobile_app/screens/basicApp/forget_pass_screen.dart';
import 'package:mobile_app/screens/basicApp/new_pass_screen.dart';
import 'package:mobile_app/screens/basicApp/otp_verify_screen.dart';
import 'package:mobile_app/screens/patient/basic_commands.dart';
import 'package:mobile_app/screens/patient/profile_patient.dart';
import 'package:mobile_app/screens/patient/settings_patient_screen.dart';
import 'package:mobile_app/screens/basicApp/choose_screen.dart';
import 'package:mobile_app/screens/basicApp/login_screen.dart';
import 'package:mobile_app/screens/basicApp/register_screen.dart';
import 'package:mobile_app/screens/basicApp/splash_screen.dart';
import 'package:mobile_app/screens/companion/companion_shell.dart';
import 'package:mobile_app/models/user_role.dart';
import 'package:mobile_app/screens/companion/patient_details_screen.dart';
import 'package:mobile_app/screens/companion/request_details_screen.dart';
import 'package:mobile_app/screens/patient/manage_commands_screen.dart';
import 'package:mobile_app/utils/orientation_aware.dart';

class RoutersGenerator {
  static final GoRouter mainRoutingInOutApp = GoRouter(
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text("This Router is not found 404"))),
    initialLocation: AppRoutes.slaphScreen,
    observers: [appRouteObserver],
    routes: [
      GoRoute(
        name: AppRoutes.slaphScreen,
        path: AppRoutes.slaphScreen,
        builder: (context, state) => const SplasScreen(),
      ),
      GoRoute(
        name: AppRoutes.chooseScreen,
        path: AppRoutes.chooseScreen,
        builder: (context, state) => const ChooseScreen(),
      ),
      GoRoute(
        name: AppRoutes.loginScreen,
        path: AppRoutes.loginScreen,
        builder: (context, state) =>
            Loginscreen(role: state.extra as UserRole? ?? UserRole.patient),
      ),
      GoRoute(
        name: AppRoutes.registerScreen,
        path: AppRoutes.registerScreen,
        builder: (context, state) =>
            RegisterScreen(role: state.extra as UserRole? ?? UserRole.patient),
      ),
      GoRoute(
        name: AppRoutes.basicCommandScreen,
        path: AppRoutes.basicCommandScreen,
        builder: (context, state) => const BasicCommands(),
      ),
      GoRoute(
        name: AppRoutes.companionShell,
        path: AppRoutes.companionShell,
        builder: (context, state) => const CompanionShell(),
      ),
      GoRoute(
        name: AppRoutes.patientDetails,
        path: '${AppRoutes.patientDetails}/:id',
        builder: (context, state) =>
            PatientDetailsScreen(patientId: state.pathParameters['id']!),
      ),
      GoRoute(
        name: AppRoutes.requestDetails,
        path: '${AppRoutes.requestDetails}/:id',
        builder: (context, state) =>
            RequestDetailsScreen(requestId: state.pathParameters['id']!),
      ),
      GoRoute(
        name: AppRoutes.forgetPass,
        path: AppRoutes.forgetPass,
        builder: (context, state) => const ForgetPass(),
      ),
      GoRoute(
        name: AppRoutes.newPass,
        path: AppRoutes.newPass,
        builder: (context, state) => const NewPassScreen(),
      ),
      GoRoute(
        name: AppRoutes.otpScreen,
        path: AppRoutes.otpScreen,
        builder: (context, state) => const OtpScreen(),
      ),
      GoRoute(
        name: AppRoutes.changedpass,
        path: AppRoutes.changedpass,
        builder: (context, state) => const PassSuccess(),
      ),
      GoRoute(
        name: AppRoutes.settingsPatient,
        path: AppRoutes.settingsPatient,
        builder: (context, state) => const PatientSettingsScreen(),
      ),
      GoRoute(
        name: AppRoutes.profilePatient,
        path: AppRoutes.profilePatient,
        builder: (context, state) {
          final patient = state.extra as Patient;

          return ProfilePatient(patient: patient);
        },
      ),
      GoRoute(
        name: AppRoutes.manageCommands,
        path: AppRoutes.manageCommands,
        builder: (context, state) => const ManageCommandsScreen(),
      ),
    ],
  );
}
