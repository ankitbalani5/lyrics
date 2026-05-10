import 'package:flutter/material.dart';

class Bhajan extends StatefulWidget {
  final String  name;
  final String bhajan;
  const Bhajan(this.name, this.bhajan);

  @override
  State<Bhajan> createState() => _BhajanState();
}

class _BhajanState extends State<Bhajan> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(iconTheme: IconThemeData(
        color: Colors.white, //change your color here
      ),
        backgroundColor: Colors.black,
        title: Text(widget.name, style: TextStyle(color: Colors.white, fontSize: 20),),

        // titleTextStyle: ,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: SingleChildScrollView(
          child: SafeArea(
            child: Column(
              children: [
                // SizedBox(height: 20,),
                // Text(widget.name, style: TextStyle(color: Colors.white, fontSize: 20),),
                SizedBox(height: 40,),
                Text(widget.bhajan, style: TextStyle(color: Colors.white70, fontSize: 16),),
                SizedBox(height: 40,),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
