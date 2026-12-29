# Dart basics
```dart
void main() {
  String name = 'Flutter';
  int amount = 100;
  final expenses = <int>[20, 30];
  print('$name: ${amount - expenses.reduce((a,b) => a+b)}');
}
```
Practice variables, functions, lists, maps, classes, null safety, Future and async/await.
Flutter widgets: Text, Row, Column, Card, ListView, Scaffold, TextField.
StatelessWidget has no mutable local state; StatefulWidget can update via setState.
Navigation: Navigator.push and Navigator.pop.
