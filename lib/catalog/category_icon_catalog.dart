import 'package:flutter/material.dart';

class CategoryIconCatalog {
  const CategoryIconCatalog._();

  // 厳選（24個）：汎用性の高い代表カテゴリのみ
  static const _items = <(String, IconData)>[
    ('タスク', Icons.task_alt),
    ('重要', Icons.priority_high),
    ('予定', Icons.event),
    ('人', Icons.people),
    ('会議', Icons.meeting_room),
    ('メール', Icons.mail),
    ('電話', Icons.phone),
    ('ドキュメント', Icons.description),
    ('チェック', Icons.checklist),
    ('買い物', Icons.shopping_cart),
    ('支払い', Icons.attach_money),
    ('仕事', Icons.work),
    ('勉強', Icons.school),
    ('ひらめき', Icons.lightbulb),
    ('設定', Icons.settings),
    ('修理', Icons.build),
    ('健康', Icons.health_and_safety),
    ('運動', Icons.fitness_center),
    ('移動', Icons.directions_walk),
    ('旅行', Icons.flight_takeoff),
    ('写真', Icons.photo),
    ('映画', Icons.movie),
    ('音楽', Icons.music_note),
    ('ブックマーク', Icons.bookmark),
  ];

  static int get length => _items.length;
  static (String, IconData) byIndex(int i) => _items[i];
  static IconData iconByIndex(int? i) =>
      (i == null || i < 0 || i >= _items.length) ? Icons.task_alt : _items[i].$2;
}
