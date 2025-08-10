Trivia World Prototype
=====================

This is a runnable Flutter prototype (Web + Android) for the Trivia World game concept.
It includes:
- Simplified world map divided into 30 labeled regions (SVG).
- Grid-based tappable regions mapped to the 30 areas.
- Timed question dialog (30/45/60s) and basic ownership coloring.
- Sample questions in assets/questions.json.

How to run
----------
1. Install Flutter SDK: https://flutter.dev/docs/get-started/install
2. Copy this project folder to your development machine.
3. From the project root, run:
   flutter pub get
   flutter run -d chrome
   (or run on android emulator)

Notes
-----
- This is a prototype. Hit-testing currently uses a grid overlay. For pixel-accurate region taps, the SVG paths must be used with a proper hit-test implementation (possible with flutter_svg DrawableRoot).
- To enable online multiplayer, integrate Firebase (instructions in the canvas doc).
