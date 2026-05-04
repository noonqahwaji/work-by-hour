// In lib/roleSelection/widget/role-continue-button.dart
import 'package:flutter/material.dart';

class RoleContinueButton extends StatelessWidget {
  final bool isEnabled;
  final String? selectedRole;
  final VoidCallback? onPressed;

  const RoleContinueButton({
    super.key,
    required this.isEnabled,
    this.selectedRole,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isEnabled
            ? () {
                if (selectedRole == 'job_seeker') {
                  Navigator.pushReplacementNamed(context, '/jobSeekerHome');
                } else if (selectedRole == 'employer') {
                  Navigator.pushReplacementNamed(context, '/employerHome');
                }
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled ? const Color(0xFF2575FC) : Colors.grey.shade400,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Continue',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '/ استمرار',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}