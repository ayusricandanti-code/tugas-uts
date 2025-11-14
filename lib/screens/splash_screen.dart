import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
	const SplashScreen({super.key});

	@override
	State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
	@override
	void initState() {
		super.initState();
		Future.delayed(const Duration(seconds: 2), () {
			if (!mounted) return;
			Navigator.of(context).pushReplacement(
				MaterialPageRoute(builder: (_) => const LoginScreen()),
			);
		});
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			body: Container(
				color: Colors.white,
				alignment: Alignment.center,
				child: Column(
					mainAxisSize: MainAxisSize.min,
					children: const [
						Icon(Icons.local_cafe, size: 72, color: Colors.brown),
						SizedBox(height: 16),
						Text(
							'Coffee Menu',
							style: TextStyle(
								fontSize: 24,
								color: Colors.brown,
								fontWeight: FontWeight.bold,
							),
						),
					],
				),
			),
		);
	}
}