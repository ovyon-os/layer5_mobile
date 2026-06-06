import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';

class Entity {
  final String entityId;
  final String state;
  final String? friendlyName;
  final String? icon;
  final String? picture;
  final Map<String, dynamic> attributes;
  final DateTime lastChanged;
  final DateTime lastUpdated;
  final String domain;
  final bool isAvailable;

  Entity({
    required this.entityId,
    required this.state,
    this.friendlyName,
    this.icon,
    this.picture,
    required this.attributes,
    required this.lastChanged,
    required this.lastUpdated,
    required this.domain,
    this.isAvailable = true,
  });

  factory Entity.fromJson(Map<String, dynamic> json) {
    final entityId = json['entity_id'] as String;
    final attrs = Map<String, dynamic>.from(json['attributes'] ?? {});

    return Entity(
      entityId: entityId,
      state: json['state']?.toString() ?? 'unavailable',
      friendlyName: attrs['friendly_name']?.toString(),
      icon: attrs['icon']?.toString(),
      picture: attrs['entity_picture']?.toString(),
      attributes: attrs,
      lastChanged: DateTime.tryParse(json['last_changed'] ?? '') ?? DateTime.now(),
      lastUpdated: DateTime.tryParse(json['last_updated'] ?? '') ?? DateTime.now(),
      domain: entityId.split('.').first,
      isAvailable: json['state']?.toString() != 'unavailable',
    );
  }

  Map<String, dynamic> toJson() => {
        'entity_id': entityId,
        'state': state,
        'attributes': attributes,
        'last_changed': lastChanged.toIso8601String(),
        'last_updated': lastUpdated.toIso8601String(),
      };

  T? attr<T>(String key) => attributes[key] as T?;

  double get numericState => double.tryParse(state) ?? 0;

  bool get isOn => state == 'on';

  String get domainLabel => domain.replaceAll('_', ' ');

  Entity copyWithState(String newState, {Map<String, dynamic>? newAttributes}) {
    return Entity(
      entityId: entityId,
      state: newState,
      friendlyName: friendlyName,
      icon: icon,
      picture: picture,
      attributes: newAttributes ?? attributes,
      lastChanged: DateTime.now(),
      lastUpdated: DateTime.now(),
      domain: domain,
      isAvailable: newState != 'unavailable',
    );
  }

  static Map<String, List<Entity>> groupByDomain(List<Entity> entities) {
    final grouped = <String, List<Entity>>{};
    for (final e in entities) {
      grouped.putIfAbsent(e.domain, () => []).add(e);
    }
    return grouped;
  }
}

class EntityColor {
  static Color? colorFromAttributes(Map<String, dynamic> attrs) {
    final rgb = attrs['rgb_color'] as List?;
    if (rgb != null && rgb.length >= 3) {
      return Color.fromARGB(255, rgb[0] as int, rgb[1] as int, rgb[2] as int);
    }
    final hs = attrs['hs_color'] as List?;
    final brightness = (attrs['brightness'] as int?) ?? 255;
    if (hs != null && hs.length >= 2) {
      return HSVColor.fromAHSV(
        1, hs[0] as double, (hs[1] as double) / 100, brightness / 255,
      ).toColor();
    }
    final xy = attrs['xy_color'] as List?;
    if (xy != null && xy.length >= 2) {
      return _xyToColor(xy[0] as double, xy[1] as double, brightness / 255);
    }
    final ct = attrs['color_temp'] as int?;
    if (ct != null) return _colorTempToColor(ct);
    return null;
  }

  static Color _xyToColor(double x, double y, double brightness) {
    final z = 1.0 - x - y;
    final Y = brightness;
    final X = (Y / y) * x;
    final Z = (Y / y) * z;
    double r = X * 1.656459 - Y * 0.502354 - Z * 0.052540;
    double g = -X * 0.291729 + Y * 1.062473 + Z * 0.046929;
    double b = -X * 0.028147 - Y * 0.060531 + Z * 0.993082;
    r = (r.clamp(0, 1) * 255);
    g = (g.clamp(0, 1) * 255);
    b = (b.clamp(0, 1) * 255);
    return Color.fromARGB(255, r.toInt(), g.toInt(), b.toInt());
  }

  static Color _colorTempToColor(int mired) {
    final temp = 1000000 ~/ mired;
    double r, g, b;
    if (temp <= 6600) {
      r = 255;
      g = 99.4708025861 * log(temp) - 161.1195681661;
    } else {
      r = 329.698727446 * pow(temp - 60, -0.1332047592);
      g = 288.1221695283 * pow(temp - 60, -0.0755148492);
    }
    if (temp >= 6600) {
      b = 255;
    } else if (temp <= 1900) {
      b = 0;
    } else {
      b = 138.5177312231 * log(temp - 10) - 305.0447927307;
    }
    return Color.fromARGB(
      255,
      r.clamp(0, 255).toInt(),
      g.clamp(0, 255).toInt(),
      b.clamp(0, 255).toInt(),
    );
  }
}
