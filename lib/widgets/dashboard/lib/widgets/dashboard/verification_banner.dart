import 'package:flutter/material.dart';

class VerificationBanner
    extends StatelessWidget {

  final bool isVerified;

  const VerificationBanner({
    super.key,
    required this.isVerified,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(

        color:
            isVerified
                ? const Color(0xFFECFDF5)
                : const Color(0xFFFEF2F2),

        borderRadius:
            BorderRadius.circular(20),
      ),

      child: Row(
        children: [

          Icon(
            isVerified
                ? Icons.verified
                : Icons.warning_amber_rounded,

            color:
                isVerified
                    ? Colors.green
                    : Colors.red,
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  isVerified
                      ? 'Verified Profile'
                      : 'Verification Pending',

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  isVerified
                      ? 'Your profile is visible to clients and searchable on the platform.'
                      : 'Your profile is under review by admin.',

                  style: TextStyle(
                    fontSize: 14,
                    color:
                        Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}