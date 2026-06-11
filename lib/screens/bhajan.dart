import 'package:flutter/material.dart';

class Bhajan extends StatefulWidget {
  final String  name;
  final String bhajan;
  const Bhajan(this.name, this.bhajan);

  @override
  State<Bhajan> createState() => _BhajanState();
}

class _BhajanState extends State<Bhajan> {
  double fontSize = 18;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        title: Text(
          widget.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: () {
              if (fontSize > 12) {
                setState(() {
                  fontSize -= 2;
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              if (fontSize < 40) {
                setState(() {
                  fontSize += 2;
                });
              }
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 30),

              Text(
                widget.bhajan,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: fontSize,
                  height: 1.8,
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
