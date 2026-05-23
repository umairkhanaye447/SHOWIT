import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CommentShimmer extends StatelessWidget {
  const CommentShimmer({super.key});

  @override
  Widget build(BuildContext context) {

    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,

      child: Column(
        children: [

          /// 🔝 HEADER SHIMMER
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [

                /// Back button placeholder
                Row(
                  children: [
                    Container(
                      height: 30,
                      width: 30,
                      color: Colors.white,
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                /// Title placeholder
                Container(
                  height: 20,
                  width: 150,
                  color: Colors.white,
                ),

                const SizedBox(height: 15),

                /// IMAGE placeholder
                Container(
                  height: MediaQuery.of(context).size.height * 0.25,
                  width: double.infinity,
                  color: Colors.white,
                ),

                const SizedBox(height: 20),

                /// Icons row placeholder
                Row(
                  children: [
                    Container(height: 20, width: 20, color: Colors.white),
                    const SizedBox(width: 20),
                    Container(height: 20, width: 20, color: Colors.white),
                  ],
                ),

                const SizedBox(height: 15),

                /// Description placeholder
                Container(
                  height: 10,
                  width: double.infinity,
                  color: Colors.white,
                ),

                const SizedBox(height: 5),

                Container(
                  height: 10,
                  width: double.infinity,
                  color: Colors.white,
                ),

                const SizedBox(height: 20),

                /// Comments title placeholder
                Container(
                  height: 15,
                  width: 120,
                  color: Colors.white,
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),

          /// 💬 COMMENTS LIST SHIMMER
          Expanded(
            child: ListView.builder(
              itemCount: 6,
              itemBuilder: (context, index) {

                return Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      /// Avatar
                      const CircleAvatar(radius: 20),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            /// Name
                            Container(
                              height: 10,
                              width: 100,
                              color: Colors.white,
                            ),

                            const SizedBox(height: 8),

                            /// Comment line 1
                            Container(
                              height: 10,
                              width: double.infinity,
                              color: Colors.white,
                            ),

                            const SizedBox(height: 5),

                            /// Comment line 2
                            Container(
                              height: 10,
                              width: 150,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          /// ⌨️ INPUT FIELD SHIMMER
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [

                /// Input box placeholder
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                /// Send button placeholder
                Container(
                  height: 30,
                  width: 30,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
