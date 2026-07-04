import 'package:flutter/material.dart';

class PracticeResultScreen extends StatelessWidget {
  final int correct;
  final int incorrect;
  final int total;

  const PracticeResultScreen({
    super.key,
    required this.correct,
    required this.incorrect,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final int percent =
    ((correct / total) * 100).round();

    String message;

    if (percent >= 90) {
      message = "🎉 Excellent!\nYou're ready for the USCIS interview.";
    } else if (percent >= 75) {
      message = "👏 Great Job!\nKeep practicing and you'll be ready soon.";
    } else if (percent >= 60) {
      message = "👍 Good Progress!\nReview the questions you missed.";
    } else {
      message = "📚 Keep Practicing!\nDon't give up. You'll improve every day.";
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Practice Result"),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [

            const SizedBox(height: 20),

            const Icon(
              Icons.emoji_events,
              color: Colors.amber,
              size: 90,
            ),

            const SizedBox(height: 20),

            Text(
              "$correct / $total",
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "$percent%",
              style: const TextStyle(
                fontSize: 28,
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [

                    ListTile(
                      leading: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      title: const Text("Correct"),
                      trailing: Text(
                        correct.toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    ListTile(
                      leading: const Icon(
                        Icons.cancel,
                        color: Colors.red,
                      ),
                      title: const Text("Didn't Know"),
                      trailing: Text(
                        incorrect.toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.home),
                label: const Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    "Back to Home",
                    style: TextStyle(
                      fontSize: 18,
                    ),
                  ),
                ),
                onPressed: () {
                  Navigator.popUntil(
                    context,
                        (route) => route.isFirst,
                  );
                },
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        height: 60,
        alignment: Alignment.center,
        color: Colors.grey.shade200,
        child: const Text(
          "Banner Ad",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}