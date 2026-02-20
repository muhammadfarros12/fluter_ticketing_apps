import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ticketing_apps/core/constants/colors.dart';
import 'package:ticketing_apps/data/local_datasources/product_local_datasource.dart';
import 'package:ticketing_apps/data/remote_datasources/auth_remote_datasource.dart';
import 'package:ticketing_apps/data/remote_datasources/product_remote_datasource.dart';
import 'package:ticketing_apps/ui/auth/bloc/auth_bloc.dart';
import 'package:ticketing_apps/ui/auth/splash_screen.dart';
import 'package:ticketing_apps/ui/product/bloc/product_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthBloc(AuthRemoteDatasource())),
        BlocProvider(create: (context) {
          final remote = ProductRemoteDatasource();
          final local = ProductLocalDatasource.instance;

          final bloc = ProductBloc(remote, local);
          bloc.add(ProductEvent.syncProducts());

          return bloc;

        }),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          dialogTheme: DialogThemeData(elevation: 0),
          textTheme: GoogleFonts.plusJakartaSansTextTheme(
            Theme.of(context).textTheme,
          ),
          appBarTheme: AppBarTheme(
            color: Colors.white,
            elevation: 0,
            titleTextStyle: GoogleFonts.plusJakartaSans(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
            iconTheme: IconThemeData(color: AppColors.black),
            centerTitle: true,
          ),
        ),
        home: SplashScreen(),
      ),
    );
  }
}
