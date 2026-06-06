import 'package:flutter_test/flutter_test.dart';
import 'package:ovyon_mobile/api/models/entity.dart';

void main() {
  group('Entity.fromJson', () {
    test('parses minimal JSON', () {
      final json = {
        'entity_id': 'sensor.temperature',
        'state': '22.5',
        'attributes': {},
        'last_changed': '2026-06-06T10:00:00.000Z',
        'last_updated': '2026-06-06T10:00:00.000Z',
      };

      final entity = Entity.fromJson(json);

      expect(entity.entityId, 'sensor.temperature');
      expect(entity.state, '22.5');
      expect(entity.domain, 'sensor');
      expect(entity.isAvailable, true);
      expect(entity.isOn, false);
      expect(entity.numericState, 22.5);
    });

    test('parses full JSON with attributes', () {
      final json = {
        'entity_id': 'light.living_room',
        'state': 'on',
        'attributes': {
          'friendly_name': 'Living Room Light',
          'brightness': 180,
          'color_temp': 350,
          'icon': 'mdi:lightbulb',
        },
        'last_changed': '2026-06-06T10:00:00.000Z',
        'last_updated': '2026-06-06T10:05:00.000Z',
      };

      final entity = Entity.fromJson(json);

      expect(entity.friendlyName, 'Living Room Light');
      expect(entity.icon, 'mdi:lightbulb');
      expect(entity.isOn, true);
      expect(entity.attr<int>('brightness'), 180);
      expect(entity.attr<int>('color_temp'), 350);
      expect(entity.domainLabel, 'light');
    });

    test('handles unavailable state', () {
      final json = {
        'entity_id': 'switch.outlet',
        'state': 'unavailable',
        'attributes': {},
        'last_changed': '',
        'last_updated': '',
      };

      final entity = Entity.fromJson(json);

      expect(entity.isAvailable, false);
      expect(entity.state, 'unavailable');
    });
  });

  group('Entity.toJson', () {
    test('round-trips correctly', () {
      final original = Entity(
        entityId: 'sensor.test',
        state: '42',
        attributes: {'unit_of_measurement': '°C'},
        lastChanged: DateTime(2026, 6, 6, 10, 0),
        lastUpdated: DateTime(2026, 6, 6, 10, 5),
        domain: 'sensor',
      );

      final json = original.toJson();
      final restored = Entity.fromJson(json);

      expect(restored.entityId, original.entityId);
      expect(restored.state, original.state);
      expect(restored.attributes['unit_of_measurement'], '°C');
    });
  });

  group('Entity.copyWithState', () {
    test('creates copy with new state', () {
      final original = Entity(
        entityId: 'light.test',
        state: 'on',
        attributes: {'brightness': 255},
        lastChanged: DateTime(2026, 6, 6, 10, 0),
        lastUpdated: DateTime(2026, 6, 6, 10, 0),
        domain: 'light',
      );

      final updated = original.copyWithState('off');

      expect(updated.state, 'off');
      expect(updated.isOn, false);
      expect(updated.entityId, original.entityId);
      expect(updated.attributes['brightness'], 255);
    });

    test('marks as unavailable', () {
      final entity = Entity(
        entityId: 'sensor.test',
        state: '10',
        attributes: {},
        lastChanged: DateTime.now(),
        lastUpdated: DateTime.now(),
        domain: 'sensor',
      );

      final unavailable = entity.copyWithState('unavailable');

      expect(unavailable.isAvailable, false);
    });
  });

  group('Entity.groupByDomain', () {
    test('groups entities by domain', () {
      final entities = [
        Entity(
          entityId: 'light.a',
          state: 'on', attributes: {},
          lastChanged: DateTime.now(), lastUpdated: DateTime.now(), domain: 'light',
        ),
        Entity(
          entityId: 'switch.b',
          state: 'off', attributes: {},
          lastChanged: DateTime.now(), lastUpdated: DateTime.now(), domain: 'switch',
        ),
        Entity(
          entityId: 'light.c',
          state: 'on', attributes: {},
          lastChanged: DateTime.now(), lastUpdated: DateTime.now(), domain: 'light',
        ),
      ];

      final grouped = Entity.groupByDomain(entities);

      expect(grouped['light'], hasLength(2));
      expect(grouped['switch'], hasLength(1));
    });
  });

  group('EntityColor', () {
    test('parses rgb_color', () {
      final color = EntityColor.colorFromAttributes({
        'rgb_color': [255, 0, 0],
      });

      expect(color, isNotNull);
      expect(color!.value, 0xFFFF0000);
    });

    test('parses hs_color', () {
      final color = EntityColor.colorFromAttributes({
        'hs_color': [0.0, 100.0],
        'brightness': 255,
      });

      expect(color, isNotNull);
    });

    test('returns null with no color data', () {
      final color = EntityColor.colorFromAttributes({});
      expect(color, isNull);
    });
  });
}
